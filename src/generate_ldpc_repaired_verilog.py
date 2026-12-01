#!/usr/bin/env python3
"""
Metaprogrammed Rate-1/2 Structured/QC-LDPC RTL generator for CORE-CC repaired_golden.

Generates:
  - verilogs/repaired_golden/ldpc_ecc.v                     (parameterized DATA_WIDTH wrapper)
  - verilogs/repaired_golden/generated/ldpc_ecc_w{4..128}.v (Layered Normalized Min-Sum 3/4 + syndrome flags)

Every generated module is bit-exact against src/ldpc_codec.py (LdpcCodec) and passes
`verilator --lint-only -Wall` cleanly.
"""

from pathlib import Path
from typing import Dict, List, Tuple

from ldpc_codec import LDPC_SUPPORTED_WIDTHS, LdpcCodec

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "verilogs" / "repaired_golden"
GEN_DIR = OUT_DIR / "generated"


def _signed_lit(bits: int, val: int) -> str:
    return f"-{bits}'sd{-val}" if val < 0 else f"{bits}'sd{val}"


def emit_ldpc_width_module(width: int) -> str:
    codec = LdpcCodec.for_width(width)
    n = codec.n
    m_base = len(codec.H_base)
    layers = codec.layers
    num_layers = len(layers)
    layer_sz = len(layers[0])
    for ly in layers:
        assert len(ly) == layer_sz, "Expected uniform layer size per width"

    # Assign edge index e = 0 .. E-1 for every (r, j) in H_dec
    cn_neighbors: List[List[int]] = [[c for c, v in enumerate(row) if v] for row in codec.H_dec]
    edge_id: Dict[Tuple[int, int], int] = {}
    edge_layer: List[int] = []
    edge_slot_j: List[Tuple[int, int]] = []
    e_cnt = 0
    row_to_layer_slot: Dict[int, Tuple[int, int]] = {}
    for ly_idx, ly in enumerate(layers):
        for slot_idx, r in enumerate(ly):
            row_to_layer_slot[r] = (ly_idx, slot_idx)
            for j in range(len(cn_neighbors[r])):
                edge_id[(r, j)] = e_cnt
                edge_layer.append(ly_idx)
                edge_slot_j.append((slot_idx, j))
                e_cnt += 1

    # Max degree seen by each CNU slot across layers
    slot_max_deg = [
        max(len(cn_neighbors[layers[ly_idx][slot_idx]]) for ly_idx in range(num_layers))
        for slot_idx in range(layer_sz)
    ]

    # Map each column c -> list of (ly_idx, slot_idx, j) where it gets updated
    col_updates: List[List[Tuple[int, int, int]]] = [[] for _ in range(n)]
    for ly_idx, ly in enumerate(layers):
        seen_cols = set()
        for slot_idx, r in enumerate(ly):
            for j, c in enumerate(cn_neighbors[r]):
                assert c not in seen_cols, f"Width {width} layer {ly_idx} column {c} conflict!"
                seen_cols.add(c)
                col_updates[c].append((ly_idx, slot_idx, j))

    layer_bits = max(1, (num_layers - 1).bit_length())
    sweep_bits = max(1, (codec.max_sweeps - 1).bit_length())
    pop_bits = n.bit_length()
    l_ch_pos = _signed_lit(7, codec.l_ch)
    l_ch_neg = _signed_lit(7, -codec.l_ch)

    lines: List[str] = [
        f"// Repaired Rate-1/2 Structured/QC-LDPC codec for DATA_WIDTH={width} (N={n}, K={width})",
        f"// Algorithm: Layered Normalized Min-Sum (3/4), max_sweeps={codec.max_sweeps}, l_ch={codec.l_ch}, t_accept={codec.t_accept}",
        "// Regenerate: /usr/bin/python3 src/generate_ldpc_repaired_verilog.py",
        "",
        f"module ldpc_ecc_w{width} (",
        "    input  wire            clk,",
        "    input  wire            rst_n,",
        "    input  wire            encode_en,",
        "    input  wire            decode_en,",
        f"    input  wire [{width-1}:0]    data_in,",
        f"    input  wire [{n-1}:0]    codeword_in,",
        f"    output reg  [{n-1}:0]    codeword_out,",
        f"    output reg  [{width-1}:0]    data_out,",
        "    output reg             error_detected,",
        "    output reg             error_corrected,",
        "    output reg             valid_out",
        ");",
        "",
        "    localparam [0:0] S_IDLE = 1'b0, S_LAYER = 1'b1;",
        f"    localparam [{layer_bits-1}:0] MAX_LAYER = {layer_bits}'d{num_layers - 1};",
        f"    localparam [{sweep_bits-1}:0] MAX_SWEEP = {sweep_bits}'d{codec.max_sweeps - 1};",
        f"    localparam [{pop_bits-1}:0] T_ACCEPT  = {pop_bits}'d{codec.t_accept};",
        "",
        "    // Systematic Encoder: G = [I_K | P^T]",
        f"    wire [{width-1}:0] parity_out;",
    ]

    for p_idx in range(width):
        taps = [f"data_in[{i}]" for i in range(width) if codec.G[i][width + p_idx]]
        expr = " ^ ".join(taps) if taps else "1'b0"
        lines.append(f"    assign parity_out[{p_idx}] = {expr};")

    lines += [
        "",
        "    // Helper arithmetic matching LdpcCodec fixed-point rules",
        "    function automatic signed [5:0] clip_v2c;",
        "        input signed [7:0] x;",
        "        begin",
        "            if (x > 8'sd31)       clip_v2c = 6'sd31;",
        "            else if (x < -8'sd31) clip_v2c = -6'sd31;",
        "            else                  clip_v2c = x[5:0];",
        "        end",
        "    endfunction",
        "",
        "    function automatic signed [6:0] sat_llr;",
        "        input signed [7:0] x;",
        "        begin",
        "            if (x > 8'sd63)       sat_llr = 7'sd63;",
        "            else if (x < -8'sd63) sat_llr = -7'sd63;",
        "            else                  sat_llr = x[6:0];",
        "        end",
        "    endfunction",
        "",
        "    /* verilator lint_off UNUSEDSIGNAL */",
        "    function automatic [4:0] abs6_to_5;",
        "        input signed [5:0] x;",
        "        reg [5:0] tmp;",
        "        begin",
        "            tmp = x[5] ? (6'd0 - x) : x;",
        "            abs6_to_5 = tmp[4:0];",
        "        end",
        "    endfunction",
        "",
        "    function automatic [4:0] scale_nms34;",
        "        input [4:0] mag;",
        "        reg [6:0] prod;",
        "        begin",
        "            prod = {2'b00, mag} + {1'b0, mag, 1'b0};",
        "            scale_nms34 = prod[6:2];",
        "        end",
        "    endfunction",
        "    /* verilator lint_on UNUSEDSIGNAL */",
        "",
        f"    function automatic [{pop_bits-1}:0] calc_popcount;",
        f"        input [{n-1}:0] v;",
        "        integer idx;",
        f"        reg [{pop_bits-1}:0] acc;",
        "        begin",
        f"            acc = {pop_bits}'d0;",
        f"            for (idx = 0; idx < {n}; idx = idx + 1) begin",
        f"                acc = acc + {{{{{pop_bits-1}{{1'b0}}}}, v[idx]}};",
        "            end",
        "            calc_popcount = acc;",
        "        end",
        "    endfunction",
        "",
        "    // Combinational zero-syndrome check on codeword_in (1-cycle clean fast path)",
        f"    wire [{m_base-1}:0] init_syn;",
    ]
    for r in range(m_base):
        taps = [f"codeword_in[{c}]" for c, v in enumerate(codec.H_base[r]) if v]
        lines.append(f"    assign init_syn[{r}] = {' ^ '.join(taps)};")
    lines += [
        "    wire init_has_error = |init_syn;",
        "",
        "    // State and LLR / C2V storage",
        "    reg state;",
        f"    reg [{layer_bits-1}:0] layer_idx;",
        f"    reg [{sweep_bits-1}:0] sweep_idx;",
        f"    reg [{n-1}:0] rx_reg;",
    ]

    for c in range(n):
        lines.append(f"    reg signed [6:0] llr_reg_{c};")
    for e in range(e_cnt):
        lines.append(f"    reg signed [5:0] c2v_reg_{e};")

    lines += [
        "",
        f"    // Layered Normalized Min-Sum Datapath ({layer_sz} parallel CNU slot(s))",
    ]
    for slot_idx in range(layer_sz):
        d_max = slot_max_deg[slot_idx]
        for j in range(d_max):
            lines.append(f"    reg signed [5:0] slot_{slot_idx}_out_c2v_{j};")
            lines.append(f"    reg signed [6:0] slot_{slot_idx}_out_llr_{j};")

        lines += [
            "    always @(*) begin : blk_cnu_slot_" + str(slot_idx),
            f"        reg signed [5:0] v2c_arr [0:{d_max-1}];",
            f"        reg [4:0]        mag_arr [0:{d_max-1}];",
            f"        reg              sgn_arr [0:{d_max-1}];",
            "        reg [3:0]        act_deg;",
            "        reg              tot_sgn;",
            "        reg [4:0]        min1;",
            "        reg [4:0]        min2;",
            "        integer          min_idx;",
            "        integer          j_i;",
            "        reg [4:0]        raw_m;",
            "        reg [4:0]        scaled_m;",
            "        reg              s_out;",
            "        reg signed [5:0] new_m;",
            "        act_deg = 4'd0;",
            f"        for (j_i = 0; j_i < {d_max}; j_i = j_i + 1) begin",
            "            v2c_arr[j_i] = 6'sd31;",
            "        end",
            "        case (layer_idx)",
        ]
        for ly_idx in range(num_layers):
            r = layers[ly_idx][slot_idx]
            nbrs = cn_neighbors[r]
            deg = len(nbrs)
            lines.append(f"            {layer_bits}'d{ly_idx}: begin")
            lines.append(f"                act_deg = 4'd{deg};")
            for j, c in enumerate(nbrs):
                eid = edge_id[(r, j)]
                lines.append(
                    f"                v2c_arr[{j}] = clip_v2c({{llr_reg_{c}[6], llr_reg_{c}}} - "
                    f"{{c2v_reg_{eid}[5], c2v_reg_{eid}[5], c2v_reg_{eid}}});"
                )
            lines.append("            end")
        lines += [
            "            default: begin",
            f"                act_deg = 4'd{d_max};",
            "            end",
            "        endcase",
            "",
            "        tot_sgn = 1'b0;",
            f"        for (j_i = 0; j_i < {d_max}; j_i = j_i + 1) begin",
            "            sgn_arr[j_i] = v2c_arr[j_i][5];",
            "            mag_arr[j_i] = abs6_to_5(v2c_arr[j_i]);",
            "            if (j_i < integer'(act_deg)) begin",
            "                tot_sgn = tot_sgn ^ sgn_arr[j_i];",
            "            end",
            "        end",
            "",
            "        min1 = 5'd31;",
            "        min2 = 5'd31;",
            "        min_idx = -1;",
            f"        for (j_i = 0; j_i < {d_max}; j_i = j_i + 1) begin",
            "            if (j_i < integer'(act_deg)) begin",
            "                if (mag_arr[j_i] < min1) begin",
            "                    min2 = min1;",
            "                    min1 = mag_arr[j_i];",
            "                    min_idx = j_i;",
            "                end else if (mag_arr[j_i] < min2) begin",
            "                    min2 = mag_arr[j_i];",
            "                end",
            "            end",
            "        end",
            "",
            f"        for (j_i = 0; j_i < {d_max}; j_i = j_i + 1) begin",
            "            s_out = tot_sgn ^ sgn_arr[j_i];",
            "            raw_m = (j_i == min_idx) ? min2 : min1;",
            "            scaled_m = scale_nms34(raw_m);",
            "            new_m = s_out ? -$signed({1'b0, scaled_m}) : $signed({1'b0, scaled_m});",
            "            slot_" + str(slot_idx) + "_out_c2v_arr(j_i)" if False else "",
        ]
        # Replace placeholder cleanly: assign unrolled out_c2v / out_llr vectors after loop using temp array
        lines.pop()  # remove placeholder
        lines += [
            f"            case (j_i)",
        ]
        for j in range(d_max):
            lines += [
                f"                {j}: begin",
                f"                    slot_{slot_idx}_out_c2v_{j} = new_m;",
                f"                    slot_{slot_idx}_out_llr_{j} = sat_llr({{v2c_arr[{j}][5], v2c_arr[{j}][5], v2c_arr[{j}]}} + {{new_m[5], new_m[5], new_m}});",
                "                end",
            ]
        lines += [
            "                default: begin end",
            "            endcase",
            "        end",
            "    end",
            "",
        ]

    # Next hard decision vector & base syndrome + popcount after current layer update
    lines.append("    // Post-layer hard decision, syndrome, and bounded-distance difference")
    for c in range(n):
        upds = col_updates[c]
        if len(upds) == num_layers:
            lines.append(f"    reg signed [6:0] next_llr_{c};")
            lines.append("    always @(*) begin")
            lines.append("        case (layer_idx)")
            for ly_idx, slot_idx, j in upds:
                lines.append(f"            {layer_bits}'d{ly_idx}: next_llr_{c} = slot_{slot_idx}_out_llr_{j};")
            lines.append(f"            default: next_llr_{c} = llr_reg_{c};")
            lines.append("        endcase")
            lines.append("    end")
        elif upds:
            lines.append(f"    reg signed [6:0] next_llr_{c};")
            lines.append("    always @(*) begin")
            lines.append(f"        next_llr_{c} = llr_reg_{c};")
            lines.append("        case (layer_idx)")
            for ly_idx, slot_idx, j in upds:
                lines.append(f"            {layer_bits}'d{ly_idx}: next_llr_{c} = slot_{slot_idx}_out_llr_{j};")
            lines.append("            default: begin end")
            lines.append("        endcase")
            lines.append("    end")
        else:
            lines.append(f"    wire signed [6:0] next_llr_{c} = llr_reg_{c};")

    lines.append(f"    wire [{n-1}:0] next_hard;")
    for c in range(n):
        lines.append("    /* verilator lint_off UNUSEDSIGNAL */")
        lines.append(f"    wire signed [6:0] next_llr_s_{c} = next_llr_{c};")
        lines.append("    /* verilator lint_on UNUSEDSIGNAL */")
        lines.append(f"    assign next_hard[{c}] = next_llr_s_{c}[6];")

    lines.append(f"    wire [{m_base-1}:0] next_syn;")
    for r in range(m_base):
        taps = [f"next_hard[{c}]" for c, v in enumerate(codec.H_base[r]) if v]
        lines.append(f"    assign next_syn[{r}] = {' ^ '.join(taps)};")
    lines += [
        "    wire next_has_error = |next_syn;",
        f"    wire [{n-1}:0] next_diff = next_hard ^ rx_reg;",
        f"    wire [{pop_bits-1}:0] diff_weight = calc_popcount(next_diff);",
        "",
        "    always @(posedge clk or negedge rst_n) begin",
        "        if (!rst_n) begin",
        "            state           <= S_IDLE;",
        f"            layer_idx       <= {layer_bits}'d0;",
        f"            sweep_idx       <= {sweep_bits}'d0;",
        f"            rx_reg          <= {n}'b0;",
        f"            codeword_out    <= {n}'b0;",
        f"            data_out        <= {width}'b0;",
        "            error_detected  <= 1'b0;",
        "            error_corrected <= 1'b0;",
        "            valid_out       <= 1'b0;",
    ]
    for c in range(n):
        lines.append(f"            llr_reg_{c} <= 7'sd0;")
    for e in range(e_cnt):
        lines.append(f"            c2v_reg_{e} <= 6'sd0;")

    lines += [
        "        end else begin",
        "            valid_out <= 1'b0;",
        "            case (state)",
        "                S_IDLE: begin",
        "                    if (encode_en) begin",
        "                        codeword_out    <= {parity_out, data_in};",
        f"                        data_out        <= {width}'b0;",
        "                        error_detected  <= 1'b0;",
        "                        error_corrected <= 1'b0;",
        "                        valid_out       <= 1'b1;",
        "                    end else if (decode_en) begin",
        "                        if (!init_has_error) begin",
        f"                            codeword_out    <= {n}'b0;",
        f"                            data_out        <= codeword_in[{width-1}:0];",
        "                            error_detected  <= 1'b0;",
        "                            error_corrected <= 1'b0;",
        "                            valid_out       <= 1'b1;",
        "                        end else begin",
        "                            rx_reg    <= codeword_in;",
        f"                            layer_idx <= {layer_bits}'d0;",
        f"                            sweep_idx <= {sweep_bits}'d0;",
    ]
    for c in range(n):
        lines.append(f"                            llr_reg_{c} <= codeword_in[{c}] ? {l_ch_neg} : {l_ch_pos};")
    for e in range(e_cnt):
        lines.append(f"                            c2v_reg_{e} <= 6'sd0;")
    lines += [
        "                            state     <= S_LAYER;",
        "                        end",
        "                    end",
        "                end",
        "                S_LAYER: begin",
    ]
    for c in range(n):
        lines.append(f"                    llr_reg_{c} <= next_llr_{c};")
    for e in range(e_cnt):
        ly_e = edge_layer[e]
        slot_e, j_e = edge_slot_j[e]
        lines.append(f"                    if (layer_idx == {layer_bits}'d{ly_e}) c2v_reg_{e} <= slot_{slot_e}_out_c2v_{j_e};")

    lines += [
        "                    if (!next_has_error) begin",
        f"                        codeword_out <= {n}'b0;",
        f"                        if ((diff_weight >= {pop_bits}'d1) && (diff_weight <= T_ACCEPT)) begin",
        f"                            data_out        <= next_hard[{width-1}:0];",
        "                            error_detected  <= 1'b1;",
        "                            error_corrected <= 1'b1;",
        "                        end else begin",
        f"                            data_out        <= rx_reg[{width-1}:0];",
        "                            error_detected  <= 1'b1;",
        "                            error_corrected <= 1'b0;",
        "                        end",
        "                        valid_out <= 1'b1;",
        "                        state     <= S_IDLE;",
        "                    end else if ((layer_idx == MAX_LAYER) && (sweep_idx == MAX_SWEEP)) begin",
        f"                        codeword_out    <= {n}'b0;",
        f"                        data_out        <= rx_reg[{width-1}:0];",
        "                        error_detected  <= 1'b1;",
        "                        error_corrected <= 1'b0;",
        "                        valid_out       <= 1'b1;",
        "                        state           <= S_IDLE;",
        "                    end else if (layer_idx == MAX_LAYER) begin",
        f"                        layer_idx <= {layer_bits}'d0;",
        "                        sweep_idx <= sweep_idx + 1'b1;",
        "                    end else begin",
        "                        layer_idx <= layer_idx + 1'b1;",
        "                    end",
        "                end",
        "                default: state <= S_IDLE;",
        "            endcase",
        "        end",
        "    end",
        "endmodule",
        "",
    ]
    return "\n".join(lines)


def emit_ldpc_wrapper() -> str:
    """Emit parameterized verilogs/repaired_golden/ldpc_ecc.v."""
    lines = [
        "// Repaired Rate-1/2 Structured/QC-LDPC Wrapper - Instantiates Generated Repaired Modules",
        "// Architecture: Layered Normalized Min-Sum (3/4) + Zero-Syndrome & Bounded-Distance Flags",
        "// Supports DATA_WIDTH 4, 8, 16, 32, 64, 128",
        "// Regenerate: /usr/bin/python3 src/generate_ldpc_repaired_verilog.py",
        "module ldpc_ecc #(",
        "    parameter DATA_WIDTH = 8",
        ") (",
        "    input  wire                    clk,",
        "    input  wire                    rst_n,",
        "    input  wire                    encode_en,",
        "    input  wire                    decode_en,",
        "    input  wire [DATA_WIDTH-1:0]   data_in,",
        "    input  wire [2*DATA_WIDTH-1:0] codeword_in,",
        "    output wire [2*DATA_WIDTH-1:0] codeword_out,",
        "    output wire [DATA_WIDTH-1:0]   data_out,",
        "    output wire                    error_detected,",
        "    output wire                    error_corrected,",
        "    output wire                    valid_out",
        ");",
        "    generate",
    ]
    for idx, w in enumerate(LDPC_SUPPORTED_WIDTHS):
        kw = "if" if idx == 0 else "else if"
        lines += [
            f"        {kw} (DATA_WIDTH == {w}) begin : g_w{w}",
            f"            ldpc_ecc_w{w} u_ldpc (",
            "                .clk(clk),",
            "                .rst_n(rst_n),",
            "                .encode_en(encode_en),",
            "                .decode_en(decode_en),",
            "                .data_in(data_in),",
            "                .codeword_in(codeword_in),",
            "                .codeword_out(codeword_out),",
            "                .data_out(data_out),",
            "                .error_detected(error_detected),",
            "                .error_corrected(error_corrected),",
            "                .valid_out(valid_out)",
            "            );",
        ]
        if idx == len(LDPC_SUPPORTED_WIDTHS) - 1:
            lines += [
                "        end else begin : g_unsupported",
                "            assign codeword_out    = {(2*DATA_WIDTH){1'b0}};",
                "            assign data_out        = {DATA_WIDTH{1'b0}};",
                "            assign error_detected  = 1'b0;",
                "            assign error_corrected = 1'b0;",
                "            assign valid_out       = 1'b0;",
                "        end",
            ]
        else:
            lines.append("        end")
    lines += ["    endgenerate", "endmodule", ""]
    return "\n".join(lines)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    GEN_DIR.mkdir(parents=True, exist_ok=True)

    wrap_path = OUT_DIR / "ldpc_ecc.v"
    wrap_path.write_text(emit_ldpc_wrapper(), encoding="utf-8")
    print(f"Wrote {wrap_path}")

    for w in LDPC_SUPPORTED_WIDTHS:
        codec = LdpcCodec.for_width(w)
        out_path = GEN_DIR / f"ldpc_ecc_w{w}.v"
        out_path.write_text(emit_ldpc_width_module(w), encoding="utf-8")
        print(
            f"Wrote {out_path} (cw={codec.n}b, layers={len(codec.layers)}x{len(codec.layers[0])}, "
            f"max_sweeps={codec.max_sweeps}, t_accept={codec.t_accept})"
        )


if __name__ == "__main__":
    main()
