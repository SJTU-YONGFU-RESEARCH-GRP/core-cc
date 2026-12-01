// Repaired Rate-1/3 Turbo(1+D+D^2, seed=42) codec for DATA_WIDTH=8 (t_bound=2)
// Architecture: Shared Max-Log-MAP SISO multiplexed over 4 half-iterations (CC1->CC2->CC1->CC2)
// Regenerate: python3 src/generate_turbo_repaired_verilog.py

/* verilator lint_off DECLFILENAME */
module turbo_siso_w8 (
    input  wire [39:0] la_bus,
    input  wire [31:0] ls_bus,
    input  wire [31:0] lp_bus,
    output wire [39:0] ext_bus
);
    function automatic [7:0] bit_cost;
        input hyp;
        input signed [5:0] llr;
        reg signed [5:0] abs_neg;
        begin
            abs_neg = -llr;
            if (hyp == 1'b0) begin
                bit_cost = (llr < 6'sd0) ? {2'b00, abs_neg} : 8'd0;
            end else begin
                bit_cost = (llr > 6'sd0) ? {2'b00, llr} : 8'd0;
            end
        end
    endfunction

    function automatic [7:0] sat_add2;
        input [7:0] a;
        input [7:0] b;
        reg [8:0] s;
        begin
            s = {1'b0, a} + {1'b0, b};
            sat_add2 = (s > 9'd255) ? 8'd255 : s[7:0];
        end
    endfunction

    function automatic [7:0] sat_add3;
        input [7:0] a;
        input [7:0] b;
        input [7:0] c;
        reg [9:0] s;
        begin
            s = {2'b00, a} + {2'b00, b} + {2'b00, c};
            sat_add3 = (s > 10'd255) ? 8'd255 : s[7:0];
        end
    endfunction

    function automatic [7:0] min2;
        input [7:0] a;
        input [7:0] b;
        begin
            min2 = (a < b) ? a : b;
        end
    endfunction

    function automatic [7:0] min4;
        input [7:0] a;
        input [7:0] b;
        input [7:0] c;
        input [7:0] d;
        begin
            min4 = min2(min2(a, b), min2(c, d));
        end
    endfunction

    function automatic signed [4:0] clamp_ext;
        input [7:0] m1;
        input [7:0] m0;
        reg signed [8:0] diff;
        begin
            diff = $signed({1'b0, m1}) - $signed({1'b0, m0});
            if (diff > 9'sd12) clamp_ext = 5'sd12;
            else if (diff < -9'sd12) clamp_ext = -5'sd12;
            else clamp_ext = diff[4:0];
        end
    endfunction

    // Unpacked LLR inputs and branch costs
    wire [7:0] alpha_0_0 = 8'd0;
    wire [7:0] alpha_0_1 = 8'd255;
    wire [7:0] alpha_0_2 = 8'd255;
    wire [7:0] alpha_0_3 = 8'd255;
    wire signed [4:0] la_0 = $signed(la_bus[4:0]);
    wire signed [3:0] ls_0 = $signed(ls_bus[3:0]);
    wire signed [3:0] lp_0 = $signed(lp_bus[3:0]);
    wire signed [5:0] lu_0 = {ls_0[3], ls_0[3], ls_0} + {la_0[4], la_0};
    wire signed [5:0] lp6_0 = {lp_0[3], lp_0[3], lp_0};
    wire [7:0] cu0_0 = bit_cost(1'b0, lu_0);
    wire [7:0] cu1_0 = bit_cost(1'b1, lu_0);
    wire [7:0] cp0_0 = bit_cost(1'b0, lp6_0);
    wire [7:0] cp1_0 = bit_cost(1'b1, lp6_0);
    wire signed [4:0] la_1 = $signed(la_bus[9:5]);
    wire signed [3:0] ls_1 = $signed(ls_bus[7:4]);
    wire signed [3:0] lp_1 = $signed(lp_bus[7:4]);
    wire signed [5:0] lu_1 = {ls_1[3], ls_1[3], ls_1} + {la_1[4], la_1};
    wire signed [5:0] lp6_1 = {lp_1[3], lp_1[3], lp_1};
    wire [7:0] cu0_1 = bit_cost(1'b0, lu_1);
    wire [7:0] cu1_1 = bit_cost(1'b1, lu_1);
    wire [7:0] cp0_1 = bit_cost(1'b0, lp6_1);
    wire [7:0] cp1_1 = bit_cost(1'b1, lp6_1);
    wire signed [4:0] la_2 = $signed(la_bus[14:10]);
    wire signed [3:0] ls_2 = $signed(ls_bus[11:8]);
    wire signed [3:0] lp_2 = $signed(lp_bus[11:8]);
    wire signed [5:0] lu_2 = {ls_2[3], ls_2[3], ls_2} + {la_2[4], la_2};
    wire signed [5:0] lp6_2 = {lp_2[3], lp_2[3], lp_2};
    wire [7:0] cu0_2 = bit_cost(1'b0, lu_2);
    wire [7:0] cu1_2 = bit_cost(1'b1, lu_2);
    wire [7:0] cp0_2 = bit_cost(1'b0, lp6_2);
    wire [7:0] cp1_2 = bit_cost(1'b1, lp6_2);
    wire signed [4:0] la_3 = $signed(la_bus[19:15]);
    wire signed [3:0] ls_3 = $signed(ls_bus[15:12]);
    wire signed [3:0] lp_3 = $signed(lp_bus[15:12]);
    wire signed [5:0] lu_3 = {ls_3[3], ls_3[3], ls_3} + {la_3[4], la_3};
    wire signed [5:0] lp6_3 = {lp_3[3], lp_3[3], lp_3};
    wire [7:0] cu0_3 = bit_cost(1'b0, lu_3);
    wire [7:0] cu1_3 = bit_cost(1'b1, lu_3);
    wire [7:0] cp0_3 = bit_cost(1'b0, lp6_3);
    wire [7:0] cp1_3 = bit_cost(1'b1, lp6_3);
    wire signed [4:0] la_4 = $signed(la_bus[24:20]);
    wire signed [3:0] ls_4 = $signed(ls_bus[19:16]);
    wire signed [3:0] lp_4 = $signed(lp_bus[19:16]);
    wire signed [5:0] lu_4 = {ls_4[3], ls_4[3], ls_4} + {la_4[4], la_4};
    wire signed [5:0] lp6_4 = {lp_4[3], lp_4[3], lp_4};
    wire [7:0] cu0_4 = bit_cost(1'b0, lu_4);
    wire [7:0] cu1_4 = bit_cost(1'b1, lu_4);
    wire [7:0] cp0_4 = bit_cost(1'b0, lp6_4);
    wire [7:0] cp1_4 = bit_cost(1'b1, lp6_4);
    wire signed [4:0] la_5 = $signed(la_bus[29:25]);
    wire signed [3:0] ls_5 = $signed(ls_bus[23:20]);
    wire signed [3:0] lp_5 = $signed(lp_bus[23:20]);
    wire signed [5:0] lu_5 = {ls_5[3], ls_5[3], ls_5} + {la_5[4], la_5};
    wire signed [5:0] lp6_5 = {lp_5[3], lp_5[3], lp_5};
    wire [7:0] cu0_5 = bit_cost(1'b0, lu_5);
    wire [7:0] cu1_5 = bit_cost(1'b1, lu_5);
    wire [7:0] cp0_5 = bit_cost(1'b0, lp6_5);
    wire [7:0] cp1_5 = bit_cost(1'b1, lp6_5);
    wire signed [4:0] la_6 = $signed(la_bus[34:30]);
    wire signed [3:0] ls_6 = $signed(ls_bus[27:24]);
    wire signed [3:0] lp_6 = $signed(lp_bus[27:24]);
    wire signed [5:0] lu_6 = {ls_6[3], ls_6[3], ls_6} + {la_6[4], la_6};
    wire signed [5:0] lp6_6 = {lp_6[3], lp_6[3], lp_6};
    wire [7:0] cu0_6 = bit_cost(1'b0, lu_6);
    wire [7:0] cu1_6 = bit_cost(1'b1, lu_6);
    wire [7:0] cp0_6 = bit_cost(1'b0, lp6_6);
    wire [7:0] cp1_6 = bit_cost(1'b1, lp6_6);
    wire signed [4:0] la_7 = $signed(la_bus[39:35]);
    wire signed [3:0] ls_7 = $signed(ls_bus[31:28]);
    wire signed [3:0] lp_7 = $signed(lp_bus[31:28]);
    wire signed [5:0] lu_7 = {ls_7[3], ls_7[3], ls_7} + {la_7[4], la_7};
    wire signed [5:0] lp6_7 = {lp_7[3], lp_7[3], lp_7};
    wire [7:0] cu0_7 = bit_cost(1'b0, lu_7);
    wire [7:0] cu1_7 = bit_cost(1'b1, lu_7);
    wire [7:0] cp0_7 = bit_cost(1'b0, lp6_7);
    wire [7:0] cp1_7 = bit_cost(1'b1, lp6_7);
    wire [7:0] a_raw_1_0 = min2(sat_add3(alpha_0_0, cu0_0, cp0_0), sat_add3(alpha_0_2, cu0_0, cp1_0));
    wire [7:0] a_raw_1_1 = min2(sat_add3(alpha_0_0, cu1_0, cp1_0), sat_add3(alpha_0_2, cu1_0, cp0_0));
    wire [7:0] a_raw_1_2 = min2(sat_add3(alpha_0_1, cu0_0, cp1_0), sat_add3(alpha_0_3, cu0_0, cp0_0));
    wire [7:0] a_raw_1_3 = min2(sat_add3(alpha_0_1, cu1_0, cp0_0), sat_add3(alpha_0_3, cu1_0, cp1_0));
    wire [7:0] a_min_1 = min4(a_raw_1_0, a_raw_1_1, a_raw_1_2, a_raw_1_3);
    wire [7:0] alpha_1_0 = a_raw_1_0 - a_min_1;
    wire [7:0] alpha_1_1 = a_raw_1_1 - a_min_1;
    wire [7:0] alpha_1_2 = a_raw_1_2 - a_min_1;
    wire [7:0] alpha_1_3 = a_raw_1_3 - a_min_1;
    wire [7:0] a_raw_2_0 = min2(sat_add3(alpha_1_0, cu0_1, cp0_1), sat_add3(alpha_1_2, cu0_1, cp1_1));
    wire [7:0] a_raw_2_1 = min2(sat_add3(alpha_1_0, cu1_1, cp1_1), sat_add3(alpha_1_2, cu1_1, cp0_1));
    wire [7:0] a_raw_2_2 = min2(sat_add3(alpha_1_1, cu0_1, cp1_1), sat_add3(alpha_1_3, cu0_1, cp0_1));
    wire [7:0] a_raw_2_3 = min2(sat_add3(alpha_1_1, cu1_1, cp0_1), sat_add3(alpha_1_3, cu1_1, cp1_1));
    wire [7:0] a_min_2 = min4(a_raw_2_0, a_raw_2_1, a_raw_2_2, a_raw_2_3);
    wire [7:0] alpha_2_0 = a_raw_2_0 - a_min_2;
    wire [7:0] alpha_2_1 = a_raw_2_1 - a_min_2;
    wire [7:0] alpha_2_2 = a_raw_2_2 - a_min_2;
    wire [7:0] alpha_2_3 = a_raw_2_3 - a_min_2;
    wire [7:0] a_raw_3_0 = min2(sat_add3(alpha_2_0, cu0_2, cp0_2), sat_add3(alpha_2_2, cu0_2, cp1_2));
    wire [7:0] a_raw_3_1 = min2(sat_add3(alpha_2_0, cu1_2, cp1_2), sat_add3(alpha_2_2, cu1_2, cp0_2));
    wire [7:0] a_raw_3_2 = min2(sat_add3(alpha_2_1, cu0_2, cp1_2), sat_add3(alpha_2_3, cu0_2, cp0_2));
    wire [7:0] a_raw_3_3 = min2(sat_add3(alpha_2_1, cu1_2, cp0_2), sat_add3(alpha_2_3, cu1_2, cp1_2));
    wire [7:0] a_min_3 = min4(a_raw_3_0, a_raw_3_1, a_raw_3_2, a_raw_3_3);
    wire [7:0] alpha_3_0 = a_raw_3_0 - a_min_3;
    wire [7:0] alpha_3_1 = a_raw_3_1 - a_min_3;
    wire [7:0] alpha_3_2 = a_raw_3_2 - a_min_3;
    wire [7:0] alpha_3_3 = a_raw_3_3 - a_min_3;
    wire [7:0] a_raw_4_0 = min2(sat_add3(alpha_3_0, cu0_3, cp0_3), sat_add3(alpha_3_2, cu0_3, cp1_3));
    wire [7:0] a_raw_4_1 = min2(sat_add3(alpha_3_0, cu1_3, cp1_3), sat_add3(alpha_3_2, cu1_3, cp0_3));
    wire [7:0] a_raw_4_2 = min2(sat_add3(alpha_3_1, cu0_3, cp1_3), sat_add3(alpha_3_3, cu0_3, cp0_3));
    wire [7:0] a_raw_4_3 = min2(sat_add3(alpha_3_1, cu1_3, cp0_3), sat_add3(alpha_3_3, cu1_3, cp1_3));
    wire [7:0] a_min_4 = min4(a_raw_4_0, a_raw_4_1, a_raw_4_2, a_raw_4_3);
    wire [7:0] alpha_4_0 = a_raw_4_0 - a_min_4;
    wire [7:0] alpha_4_1 = a_raw_4_1 - a_min_4;
    wire [7:0] alpha_4_2 = a_raw_4_2 - a_min_4;
    wire [7:0] alpha_4_3 = a_raw_4_3 - a_min_4;
    wire [7:0] a_raw_5_0 = min2(sat_add3(alpha_4_0, cu0_4, cp0_4), sat_add3(alpha_4_2, cu0_4, cp1_4));
    wire [7:0] a_raw_5_1 = min2(sat_add3(alpha_4_0, cu1_4, cp1_4), sat_add3(alpha_4_2, cu1_4, cp0_4));
    wire [7:0] a_raw_5_2 = min2(sat_add3(alpha_4_1, cu0_4, cp1_4), sat_add3(alpha_4_3, cu0_4, cp0_4));
    wire [7:0] a_raw_5_3 = min2(sat_add3(alpha_4_1, cu1_4, cp0_4), sat_add3(alpha_4_3, cu1_4, cp1_4));
    wire [7:0] a_min_5 = min4(a_raw_5_0, a_raw_5_1, a_raw_5_2, a_raw_5_3);
    wire [7:0] alpha_5_0 = a_raw_5_0 - a_min_5;
    wire [7:0] alpha_5_1 = a_raw_5_1 - a_min_5;
    wire [7:0] alpha_5_2 = a_raw_5_2 - a_min_5;
    wire [7:0] alpha_5_3 = a_raw_5_3 - a_min_5;
    wire [7:0] a_raw_6_0 = min2(sat_add3(alpha_5_0, cu0_5, cp0_5), sat_add3(alpha_5_2, cu0_5, cp1_5));
    wire [7:0] a_raw_6_1 = min2(sat_add3(alpha_5_0, cu1_5, cp1_5), sat_add3(alpha_5_2, cu1_5, cp0_5));
    wire [7:0] a_raw_6_2 = min2(sat_add3(alpha_5_1, cu0_5, cp1_5), sat_add3(alpha_5_3, cu0_5, cp0_5));
    wire [7:0] a_raw_6_3 = min2(sat_add3(alpha_5_1, cu1_5, cp0_5), sat_add3(alpha_5_3, cu1_5, cp1_5));
    wire [7:0] a_min_6 = min4(a_raw_6_0, a_raw_6_1, a_raw_6_2, a_raw_6_3);
    wire [7:0] alpha_6_0 = a_raw_6_0 - a_min_6;
    wire [7:0] alpha_6_1 = a_raw_6_1 - a_min_6;
    wire [7:0] alpha_6_2 = a_raw_6_2 - a_min_6;
    wire [7:0] alpha_6_3 = a_raw_6_3 - a_min_6;
    wire [7:0] a_raw_7_0 = min2(sat_add3(alpha_6_0, cu0_6, cp0_6), sat_add3(alpha_6_2, cu0_6, cp1_6));
    wire [7:0] a_raw_7_1 = min2(sat_add3(alpha_6_0, cu1_6, cp1_6), sat_add3(alpha_6_2, cu1_6, cp0_6));
    wire [7:0] a_raw_7_2 = min2(sat_add3(alpha_6_1, cu0_6, cp1_6), sat_add3(alpha_6_3, cu0_6, cp0_6));
    wire [7:0] a_raw_7_3 = min2(sat_add3(alpha_6_1, cu1_6, cp0_6), sat_add3(alpha_6_3, cu1_6, cp1_6));
    wire [7:0] a_min_7 = min4(a_raw_7_0, a_raw_7_1, a_raw_7_2, a_raw_7_3);
    wire [7:0] alpha_7_0 = a_raw_7_0 - a_min_7;
    wire [7:0] alpha_7_1 = a_raw_7_1 - a_min_7;
    wire [7:0] alpha_7_2 = a_raw_7_2 - a_min_7;
    wire [7:0] alpha_7_3 = a_raw_7_3 - a_min_7;
    wire [7:0] beta_8_0 = 8'd0;
    wire [7:0] beta_8_1 = 8'd0;
    wire [7:0] beta_8_2 = 8'd0;
    wire [7:0] beta_8_3 = 8'd0;
    wire [7:0] b_raw_7_0 = min2(sat_add3(beta_8_0, cu0_7, cp0_7), sat_add3(beta_8_1, cu1_7, cp1_7));
    wire [7:0] b_raw_7_1 = min2(sat_add3(beta_8_2, cu0_7, cp1_7), sat_add3(beta_8_3, cu1_7, cp0_7));
    wire [7:0] b_raw_7_2 = min2(sat_add3(beta_8_0, cu0_7, cp1_7), sat_add3(beta_8_1, cu1_7, cp0_7));
    wire [7:0] b_raw_7_3 = min2(sat_add3(beta_8_2, cu0_7, cp0_7), sat_add3(beta_8_3, cu1_7, cp1_7));
    wire [7:0] b_min_7 = min4(b_raw_7_0, b_raw_7_1, b_raw_7_2, b_raw_7_3);
    wire [7:0] beta_7_0 = b_raw_7_0 - b_min_7;
    wire [7:0] beta_7_1 = b_raw_7_1 - b_min_7;
    wire [7:0] beta_7_2 = b_raw_7_2 - b_min_7;
    wire [7:0] beta_7_3 = b_raw_7_3 - b_min_7;
    wire [7:0] b_raw_6_0 = min2(sat_add3(beta_7_0, cu0_6, cp0_6), sat_add3(beta_7_1, cu1_6, cp1_6));
    wire [7:0] b_raw_6_1 = min2(sat_add3(beta_7_2, cu0_6, cp1_6), sat_add3(beta_7_3, cu1_6, cp0_6));
    wire [7:0] b_raw_6_2 = min2(sat_add3(beta_7_0, cu0_6, cp1_6), sat_add3(beta_7_1, cu1_6, cp0_6));
    wire [7:0] b_raw_6_3 = min2(sat_add3(beta_7_2, cu0_6, cp0_6), sat_add3(beta_7_3, cu1_6, cp1_6));
    wire [7:0] b_min_6 = min4(b_raw_6_0, b_raw_6_1, b_raw_6_2, b_raw_6_3);
    wire [7:0] beta_6_0 = b_raw_6_0 - b_min_6;
    wire [7:0] beta_6_1 = b_raw_6_1 - b_min_6;
    wire [7:0] beta_6_2 = b_raw_6_2 - b_min_6;
    wire [7:0] beta_6_3 = b_raw_6_3 - b_min_6;
    wire [7:0] b_raw_5_0 = min2(sat_add3(beta_6_0, cu0_5, cp0_5), sat_add3(beta_6_1, cu1_5, cp1_5));
    wire [7:0] b_raw_5_1 = min2(sat_add3(beta_6_2, cu0_5, cp1_5), sat_add3(beta_6_3, cu1_5, cp0_5));
    wire [7:0] b_raw_5_2 = min2(sat_add3(beta_6_0, cu0_5, cp1_5), sat_add3(beta_6_1, cu1_5, cp0_5));
    wire [7:0] b_raw_5_3 = min2(sat_add3(beta_6_2, cu0_5, cp0_5), sat_add3(beta_6_3, cu1_5, cp1_5));
    wire [7:0] b_min_5 = min4(b_raw_5_0, b_raw_5_1, b_raw_5_2, b_raw_5_3);
    wire [7:0] beta_5_0 = b_raw_5_0 - b_min_5;
    wire [7:0] beta_5_1 = b_raw_5_1 - b_min_5;
    wire [7:0] beta_5_2 = b_raw_5_2 - b_min_5;
    wire [7:0] beta_5_3 = b_raw_5_3 - b_min_5;
    wire [7:0] b_raw_4_0 = min2(sat_add3(beta_5_0, cu0_4, cp0_4), sat_add3(beta_5_1, cu1_4, cp1_4));
    wire [7:0] b_raw_4_1 = min2(sat_add3(beta_5_2, cu0_4, cp1_4), sat_add3(beta_5_3, cu1_4, cp0_4));
    wire [7:0] b_raw_4_2 = min2(sat_add3(beta_5_0, cu0_4, cp1_4), sat_add3(beta_5_1, cu1_4, cp0_4));
    wire [7:0] b_raw_4_3 = min2(sat_add3(beta_5_2, cu0_4, cp0_4), sat_add3(beta_5_3, cu1_4, cp1_4));
    wire [7:0] b_min_4 = min4(b_raw_4_0, b_raw_4_1, b_raw_4_2, b_raw_4_3);
    wire [7:0] beta_4_0 = b_raw_4_0 - b_min_4;
    wire [7:0] beta_4_1 = b_raw_4_1 - b_min_4;
    wire [7:0] beta_4_2 = b_raw_4_2 - b_min_4;
    wire [7:0] beta_4_3 = b_raw_4_3 - b_min_4;
    wire [7:0] b_raw_3_0 = min2(sat_add3(beta_4_0, cu0_3, cp0_3), sat_add3(beta_4_1, cu1_3, cp1_3));
    wire [7:0] b_raw_3_1 = min2(sat_add3(beta_4_2, cu0_3, cp1_3), sat_add3(beta_4_3, cu1_3, cp0_3));
    wire [7:0] b_raw_3_2 = min2(sat_add3(beta_4_0, cu0_3, cp1_3), sat_add3(beta_4_1, cu1_3, cp0_3));
    wire [7:0] b_raw_3_3 = min2(sat_add3(beta_4_2, cu0_3, cp0_3), sat_add3(beta_4_3, cu1_3, cp1_3));
    wire [7:0] b_min_3 = min4(b_raw_3_0, b_raw_3_1, b_raw_3_2, b_raw_3_3);
    wire [7:0] beta_3_0 = b_raw_3_0 - b_min_3;
    wire [7:0] beta_3_1 = b_raw_3_1 - b_min_3;
    wire [7:0] beta_3_2 = b_raw_3_2 - b_min_3;
    wire [7:0] beta_3_3 = b_raw_3_3 - b_min_3;
    wire [7:0] b_raw_2_0 = min2(sat_add3(beta_3_0, cu0_2, cp0_2), sat_add3(beta_3_1, cu1_2, cp1_2));
    wire [7:0] b_raw_2_1 = min2(sat_add3(beta_3_2, cu0_2, cp1_2), sat_add3(beta_3_3, cu1_2, cp0_2));
    wire [7:0] b_raw_2_2 = min2(sat_add3(beta_3_0, cu0_2, cp1_2), sat_add3(beta_3_1, cu1_2, cp0_2));
    wire [7:0] b_raw_2_3 = min2(sat_add3(beta_3_2, cu0_2, cp0_2), sat_add3(beta_3_3, cu1_2, cp1_2));
    wire [7:0] b_min_2 = min4(b_raw_2_0, b_raw_2_1, b_raw_2_2, b_raw_2_3);
    wire [7:0] beta_2_0 = b_raw_2_0 - b_min_2;
    wire [7:0] beta_2_1 = b_raw_2_1 - b_min_2;
    wire [7:0] beta_2_2 = b_raw_2_2 - b_min_2;
    wire [7:0] beta_2_3 = b_raw_2_3 - b_min_2;
    wire [7:0] b_raw_1_0 = min2(sat_add3(beta_2_0, cu0_1, cp0_1), sat_add3(beta_2_1, cu1_1, cp1_1));
    wire [7:0] b_raw_1_1 = min2(sat_add3(beta_2_2, cu0_1, cp1_1), sat_add3(beta_2_3, cu1_1, cp0_1));
    wire [7:0] b_raw_1_2 = min2(sat_add3(beta_2_0, cu0_1, cp1_1), sat_add3(beta_2_1, cu1_1, cp0_1));
    wire [7:0] b_raw_1_3 = min2(sat_add3(beta_2_2, cu0_1, cp0_1), sat_add3(beta_2_3, cu1_1, cp1_1));
    wire [7:0] b_min_1 = min4(b_raw_1_0, b_raw_1_1, b_raw_1_2, b_raw_1_3);
    wire [7:0] beta_1_0 = b_raw_1_0 - b_min_1;
    wire [7:0] beta_1_1 = b_raw_1_1 - b_min_1;
    wire [7:0] beta_1_2 = b_raw_1_2 - b_min_1;
    wire [7:0] beta_1_3 = b_raw_1_3 - b_min_1;
    wire [7:0] m0_0 = min4(sat_add3(alpha_0_0, cp0_0, beta_1_0), sat_add3(alpha_0_1, cp1_0, beta_1_2), sat_add3(alpha_0_2, cp1_0, beta_1_0), sat_add3(alpha_0_3, cp0_0, beta_1_2));
    wire [7:0] m1_0 = min4(sat_add3(alpha_0_0, cp1_0, beta_1_1), sat_add3(alpha_0_1, cp0_0, beta_1_3), sat_add3(alpha_0_2, cp0_0, beta_1_1), sat_add3(alpha_0_3, cp1_0, beta_1_3));
    wire signed [4:0] ext_0 = clamp_ext(m1_0, m0_0);
    assign ext_bus[4:0] = ext_0;
    wire [7:0] m0_1 = min4(sat_add3(alpha_1_0, cp0_1, beta_2_0), sat_add3(alpha_1_1, cp1_1, beta_2_2), sat_add3(alpha_1_2, cp1_1, beta_2_0), sat_add3(alpha_1_3, cp0_1, beta_2_2));
    wire [7:0] m1_1 = min4(sat_add3(alpha_1_0, cp1_1, beta_2_1), sat_add3(alpha_1_1, cp0_1, beta_2_3), sat_add3(alpha_1_2, cp0_1, beta_2_1), sat_add3(alpha_1_3, cp1_1, beta_2_3));
    wire signed [4:0] ext_1 = clamp_ext(m1_1, m0_1);
    assign ext_bus[9:5] = ext_1;
    wire [7:0] m0_2 = min4(sat_add3(alpha_2_0, cp0_2, beta_3_0), sat_add3(alpha_2_1, cp1_2, beta_3_2), sat_add3(alpha_2_2, cp1_2, beta_3_0), sat_add3(alpha_2_3, cp0_2, beta_3_2));
    wire [7:0] m1_2 = min4(sat_add3(alpha_2_0, cp1_2, beta_3_1), sat_add3(alpha_2_1, cp0_2, beta_3_3), sat_add3(alpha_2_2, cp0_2, beta_3_1), sat_add3(alpha_2_3, cp1_2, beta_3_3));
    wire signed [4:0] ext_2 = clamp_ext(m1_2, m0_2);
    assign ext_bus[14:10] = ext_2;
    wire [7:0] m0_3 = min4(sat_add3(alpha_3_0, cp0_3, beta_4_0), sat_add3(alpha_3_1, cp1_3, beta_4_2), sat_add3(alpha_3_2, cp1_3, beta_4_0), sat_add3(alpha_3_3, cp0_3, beta_4_2));
    wire [7:0] m1_3 = min4(sat_add3(alpha_3_0, cp1_3, beta_4_1), sat_add3(alpha_3_1, cp0_3, beta_4_3), sat_add3(alpha_3_2, cp0_3, beta_4_1), sat_add3(alpha_3_3, cp1_3, beta_4_3));
    wire signed [4:0] ext_3 = clamp_ext(m1_3, m0_3);
    assign ext_bus[19:15] = ext_3;
    wire [7:0] m0_4 = min4(sat_add3(alpha_4_0, cp0_4, beta_5_0), sat_add3(alpha_4_1, cp1_4, beta_5_2), sat_add3(alpha_4_2, cp1_4, beta_5_0), sat_add3(alpha_4_3, cp0_4, beta_5_2));
    wire [7:0] m1_4 = min4(sat_add3(alpha_4_0, cp1_4, beta_5_1), sat_add3(alpha_4_1, cp0_4, beta_5_3), sat_add3(alpha_4_2, cp0_4, beta_5_1), sat_add3(alpha_4_3, cp1_4, beta_5_3));
    wire signed [4:0] ext_4 = clamp_ext(m1_4, m0_4);
    assign ext_bus[24:20] = ext_4;
    wire [7:0] m0_5 = min4(sat_add3(alpha_5_0, cp0_5, beta_6_0), sat_add3(alpha_5_1, cp1_5, beta_6_2), sat_add3(alpha_5_2, cp1_5, beta_6_0), sat_add3(alpha_5_3, cp0_5, beta_6_2));
    wire [7:0] m1_5 = min4(sat_add3(alpha_5_0, cp1_5, beta_6_1), sat_add3(alpha_5_1, cp0_5, beta_6_3), sat_add3(alpha_5_2, cp0_5, beta_6_1), sat_add3(alpha_5_3, cp1_5, beta_6_3));
    wire signed [4:0] ext_5 = clamp_ext(m1_5, m0_5);
    assign ext_bus[29:25] = ext_5;
    wire [7:0] m0_6 = min4(sat_add3(alpha_6_0, cp0_6, beta_7_0), sat_add3(alpha_6_1, cp1_6, beta_7_2), sat_add3(alpha_6_2, cp1_6, beta_7_0), sat_add3(alpha_6_3, cp0_6, beta_7_2));
    wire [7:0] m1_6 = min4(sat_add3(alpha_6_0, cp1_6, beta_7_1), sat_add3(alpha_6_1, cp0_6, beta_7_3), sat_add3(alpha_6_2, cp0_6, beta_7_1), sat_add3(alpha_6_3, cp1_6, beta_7_3));
    wire signed [4:0] ext_6 = clamp_ext(m1_6, m0_6);
    assign ext_bus[34:30] = ext_6;
    wire [7:0] m0_7 = min4(sat_add3(alpha_7_0, cp0_7, beta_8_0), sat_add3(alpha_7_1, cp1_7, beta_8_2), sat_add3(alpha_7_2, cp1_7, beta_8_0), sat_add3(alpha_7_3, cp0_7, beta_8_2));
    wire [7:0] m1_7 = min4(sat_add3(alpha_7_0, cp1_7, beta_8_1), sat_add3(alpha_7_1, cp0_7, beta_8_3), sat_add3(alpha_7_2, cp0_7, beta_8_1), sat_add3(alpha_7_3, cp1_7, beta_8_3));
    wire signed [4:0] ext_7 = clamp_ext(m1_7, m0_7);
    assign ext_bus[39:35] = ext_7;
endmodule
/* verilator lint_on DECLFILENAME */

module turbo_ecc_w8 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [7:0]    data_in,
    input  wire [23:0]    codeword_in,
    output reg  [23:0]    codeword_out,
    output reg  [7:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);
    // Combinational Encoder
    wire [7:0] enc_inter;
    assign enc_inter[3] = data_in[0];
    assign enc_inter[4] = data_in[1];
    assign enc_inter[6] = data_in[2];
    assign enc_inter[7] = data_in[3];
    assign enc_inter[2] = data_in[4];
    assign enc_inter[5] = data_in[5];
    assign enc_inter[0] = data_in[6];
    assign enc_inter[1] = data_in[7];
    wire [7:0] enc_par1;
    assign enc_par1[0] = data_in[0] ^ 1'b0 ^ 1'b0;
    assign enc_par1[1] = data_in[1] ^ data_in[0] ^ 1'b0;
    assign enc_par1[2] = data_in[2] ^ data_in[1] ^ data_in[0];
    assign enc_par1[3] = data_in[3] ^ data_in[2] ^ data_in[1];
    assign enc_par1[4] = data_in[4] ^ data_in[3] ^ data_in[2];
    assign enc_par1[5] = data_in[5] ^ data_in[4] ^ data_in[3];
    assign enc_par1[6] = data_in[6] ^ data_in[5] ^ data_in[4];
    assign enc_par1[7] = data_in[7] ^ data_in[6] ^ data_in[5];
    wire [7:0] enc_par2;
    assign enc_par2[0] = enc_inter[0] ^ 1'b0 ^ 1'b0;
    assign enc_par2[1] = enc_inter[1] ^ enc_inter[0] ^ 1'b0;
    assign enc_par2[2] = enc_inter[2] ^ enc_inter[1] ^ enc_inter[0];
    assign enc_par2[3] = enc_inter[3] ^ enc_inter[2] ^ enc_inter[1];
    assign enc_par2[4] = enc_inter[4] ^ enc_inter[3] ^ enc_inter[2];
    assign enc_par2[5] = enc_inter[5] ^ enc_inter[4] ^ enc_inter[3];
    assign enc_par2[6] = enc_inter[6] ^ enc_inter[5] ^ enc_inter[4];
    assign enc_par2[7] = enc_inter[7] ^ enc_inter[6] ^ enc_inter[5];
    wire [23:0] encoded_cw = {enc_par2, enc_par1, data_in};

    localparam [2:0] S_IDLE = 3'd0, S_C1_A = 3'd1, S_C2_A = 3'd2, S_C1_B = 3'd3, S_C2_B = 3'd4;
    reg [2:0] state;
    reg [23:0] cw_reg;
    reg [39:0] la_reg;
    reg [39:0] ext1b_reg;

    // Channel LLRs from latched codeword_in (+/-4)
    wire [31:0] ls1_bus;
    wire [31:0] lp1_bus;
    wire [31:0] ls2_bus;
    wire [31:0] lp2_bus;
    assign ls1_bus[3:0] = cw_reg[0] ? -4'sd4 : 4'sd4;
    assign lp1_bus[3:0] = cw_reg[8] ? -4'sd4 : 4'sd4;
    assign lp2_bus[3:0] = cw_reg[16] ? -4'sd4 : 4'sd4;
    assign ls1_bus[7:4] = cw_reg[1] ? -4'sd4 : 4'sd4;
    assign lp1_bus[7:4] = cw_reg[9] ? -4'sd4 : 4'sd4;
    assign lp2_bus[7:4] = cw_reg[17] ? -4'sd4 : 4'sd4;
    assign ls1_bus[11:8] = cw_reg[2] ? -4'sd4 : 4'sd4;
    assign lp1_bus[11:8] = cw_reg[10] ? -4'sd4 : 4'sd4;
    assign lp2_bus[11:8] = cw_reg[18] ? -4'sd4 : 4'sd4;
    assign ls1_bus[15:12] = cw_reg[3] ? -4'sd4 : 4'sd4;
    assign lp1_bus[15:12] = cw_reg[11] ? -4'sd4 : 4'sd4;
    assign lp2_bus[15:12] = cw_reg[19] ? -4'sd4 : 4'sd4;
    assign ls1_bus[19:16] = cw_reg[4] ? -4'sd4 : 4'sd4;
    assign lp1_bus[19:16] = cw_reg[12] ? -4'sd4 : 4'sd4;
    assign lp2_bus[19:16] = cw_reg[20] ? -4'sd4 : 4'sd4;
    assign ls1_bus[23:20] = cw_reg[5] ? -4'sd4 : 4'sd4;
    assign lp1_bus[23:20] = cw_reg[13] ? -4'sd4 : 4'sd4;
    assign lp2_bus[23:20] = cw_reg[21] ? -4'sd4 : 4'sd4;
    assign ls1_bus[27:24] = cw_reg[6] ? -4'sd4 : 4'sd4;
    assign lp1_bus[27:24] = cw_reg[14] ? -4'sd4 : 4'sd4;
    assign lp2_bus[27:24] = cw_reg[22] ? -4'sd4 : 4'sd4;
    assign ls1_bus[31:28] = cw_reg[7] ? -4'sd4 : 4'sd4;
    assign lp1_bus[31:28] = cw_reg[15] ? -4'sd4 : 4'sd4;
    assign lp2_bus[31:28] = cw_reg[23] ? -4'sd4 : 4'sd4;
    assign ls2_bus[15:12] = ls1_bus[3:0];
    assign ls2_bus[19:16] = ls1_bus[7:4];
    assign ls2_bus[27:24] = ls1_bus[11:8];
    assign ls2_bus[31:28] = ls1_bus[15:12];
    assign ls2_bus[11:8] = ls1_bus[19:16];
    assign ls2_bus[23:20] = ls1_bus[23:20];
    assign ls2_bus[3:0] = ls1_bus[27:24];
    assign ls2_bus[7:4] = ls1_bus[31:28];

    wire is_cc2 = (state == S_C2_A) || (state == S_C2_B);
    wire [31:0] active_ls = is_cc2 ? ls2_bus : ls1_bus;
    wire [31:0] active_lp = is_cc2 ? lp2_bus : lp1_bus;
    wire [39:0] siso_ext_bus;

    turbo_siso_w8 u_siso (
        .la_bus(la_reg),
        .ls_bus(active_ls),
        .lp_bus(active_lp),
        .ext_bus(siso_ext_bus)
    );

    // Permute and depermute extrinsic vectors
    wire [39:0] ext_permuted;
    wire [39:0] ext_depermuted;
    assign ext_permuted[19:15] = siso_ext_bus[4:0];
    assign ext_depermuted[4:0] = siso_ext_bus[19:15];
    assign ext_permuted[24:20] = siso_ext_bus[9:5];
    assign ext_depermuted[9:5] = siso_ext_bus[24:20];
    assign ext_permuted[34:30] = siso_ext_bus[14:10];
    assign ext_depermuted[14:10] = siso_ext_bus[34:30];
    assign ext_permuted[39:35] = siso_ext_bus[19:15];
    assign ext_depermuted[19:15] = siso_ext_bus[39:35];
    assign ext_permuted[14:10] = siso_ext_bus[24:20];
    assign ext_depermuted[24:20] = siso_ext_bus[14:10];
    assign ext_permuted[29:25] = siso_ext_bus[29:25];
    assign ext_depermuted[29:25] = siso_ext_bus[29:25];
    assign ext_permuted[4:0] = siso_ext_bus[34:30];
    assign ext_depermuted[34:30] = siso_ext_bus[4:0];
    assign ext_permuted[9:5] = siso_ext_bus[39:35];
    assign ext_depermuted[39:35] = siso_ext_bus[9:5];

    // Final LLR hard decision and combinational re-encode flags (computed in S_C2_B)
    wire [7:0] dec_data_comb;
    wire signed [3:0] final_ls_0 = $signed(ls1_bus[3:0]);
    wire signed [4:0] final_ext1_0 = $signed(ext1b_reg[4:0]);
    wire signed [4:0] final_ext2_0 = $signed(ext_depermuted[4:0]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_0 = {final_ls_0[3], final_ls_0[3], final_ls_0} + {final_ext1_0[4], final_ext1_0} + {final_ext2_0[4], final_ext2_0};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[0] = l_tot_0[5];
    wire signed [3:0] final_ls_1 = $signed(ls1_bus[7:4]);
    wire signed [4:0] final_ext1_1 = $signed(ext1b_reg[9:5]);
    wire signed [4:0] final_ext2_1 = $signed(ext_depermuted[9:5]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_1 = {final_ls_1[3], final_ls_1[3], final_ls_1} + {final_ext1_1[4], final_ext1_1} + {final_ext2_1[4], final_ext2_1};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[1] = l_tot_1[5];
    wire signed [3:0] final_ls_2 = $signed(ls1_bus[11:8]);
    wire signed [4:0] final_ext1_2 = $signed(ext1b_reg[14:10]);
    wire signed [4:0] final_ext2_2 = $signed(ext_depermuted[14:10]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_2 = {final_ls_2[3], final_ls_2[3], final_ls_2} + {final_ext1_2[4], final_ext1_2} + {final_ext2_2[4], final_ext2_2};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[2] = l_tot_2[5];
    wire signed [3:0] final_ls_3 = $signed(ls1_bus[15:12]);
    wire signed [4:0] final_ext1_3 = $signed(ext1b_reg[19:15]);
    wire signed [4:0] final_ext2_3 = $signed(ext_depermuted[19:15]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_3 = {final_ls_3[3], final_ls_3[3], final_ls_3} + {final_ext1_3[4], final_ext1_3} + {final_ext2_3[4], final_ext2_3};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[3] = l_tot_3[5];
    wire signed [3:0] final_ls_4 = $signed(ls1_bus[19:16]);
    wire signed [4:0] final_ext1_4 = $signed(ext1b_reg[24:20]);
    wire signed [4:0] final_ext2_4 = $signed(ext_depermuted[24:20]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_4 = {final_ls_4[3], final_ls_4[3], final_ls_4} + {final_ext1_4[4], final_ext1_4} + {final_ext2_4[4], final_ext2_4};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[4] = l_tot_4[5];
    wire signed [3:0] final_ls_5 = $signed(ls1_bus[23:20]);
    wire signed [4:0] final_ext1_5 = $signed(ext1b_reg[29:25]);
    wire signed [4:0] final_ext2_5 = $signed(ext_depermuted[29:25]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_5 = {final_ls_5[3], final_ls_5[3], final_ls_5} + {final_ext1_5[4], final_ext1_5} + {final_ext2_5[4], final_ext2_5};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[5] = l_tot_5[5];
    wire signed [3:0] final_ls_6 = $signed(ls1_bus[27:24]);
    wire signed [4:0] final_ext1_6 = $signed(ext1b_reg[34:30]);
    wire signed [4:0] final_ext2_6 = $signed(ext_depermuted[34:30]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_6 = {final_ls_6[3], final_ls_6[3], final_ls_6} + {final_ext1_6[4], final_ext1_6} + {final_ext2_6[4], final_ext2_6};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[6] = l_tot_6[5];
    wire signed [3:0] final_ls_7 = $signed(ls1_bus[31:28]);
    wire signed [4:0] final_ext1_7 = $signed(ext1b_reg[39:35]);
    wire signed [4:0] final_ext2_7 = $signed(ext_depermuted[39:35]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_7 = {final_ls_7[3], final_ls_7[3], final_ls_7} + {final_ext1_7[4], final_ext1_7} + {final_ext2_7[4], final_ext2_7};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[7] = l_tot_7[5];
    wire [7:0] reenc_inter;
    assign reenc_inter[3] = dec_data_comb[0];
    assign reenc_inter[4] = dec_data_comb[1];
    assign reenc_inter[6] = dec_data_comb[2];
    assign reenc_inter[7] = dec_data_comb[3];
    assign reenc_inter[2] = dec_data_comb[4];
    assign reenc_inter[5] = dec_data_comb[5];
    assign reenc_inter[0] = dec_data_comb[6];
    assign reenc_inter[1] = dec_data_comb[7];
    wire [7:0] reenc_par1;
    assign reenc_par1[0] = dec_data_comb[0] ^ 1'b0 ^ 1'b0;
    assign reenc_par1[1] = dec_data_comb[1] ^ dec_data_comb[0] ^ 1'b0;
    assign reenc_par1[2] = dec_data_comb[2] ^ dec_data_comb[1] ^ dec_data_comb[0];
    assign reenc_par1[3] = dec_data_comb[3] ^ dec_data_comb[2] ^ dec_data_comb[1];
    assign reenc_par1[4] = dec_data_comb[4] ^ dec_data_comb[3] ^ dec_data_comb[2];
    assign reenc_par1[5] = dec_data_comb[5] ^ dec_data_comb[4] ^ dec_data_comb[3];
    assign reenc_par1[6] = dec_data_comb[6] ^ dec_data_comb[5] ^ dec_data_comb[4];
    assign reenc_par1[7] = dec_data_comb[7] ^ dec_data_comb[6] ^ dec_data_comb[5];
    wire [7:0] reenc_par2;
    assign reenc_par2[0] = reenc_inter[0] ^ 1'b0 ^ 1'b0;
    assign reenc_par2[1] = reenc_inter[1] ^ reenc_inter[0] ^ 1'b0;
    assign reenc_par2[2] = reenc_inter[2] ^ reenc_inter[1] ^ reenc_inter[0];
    assign reenc_par2[3] = reenc_inter[3] ^ reenc_inter[2] ^ reenc_inter[1];
    assign reenc_par2[4] = reenc_inter[4] ^ reenc_inter[3] ^ reenc_inter[2];
    assign reenc_par2[5] = reenc_inter[5] ^ reenc_inter[4] ^ reenc_inter[3];
    assign reenc_par2[6] = reenc_inter[6] ^ reenc_inter[5] ^ reenc_inter[4];
    assign reenc_par2[7] = reenc_inter[7] ^ reenc_inter[6] ^ reenc_inter[5];
    wire [23:0] reencoded_cw = {reenc_par2, reenc_par1, dec_data_comb};
    wire [23:0] err_diff = reencoded_cw ^ cw_reg;
    function automatic [4:0] calc_popcount;
        input [23:0] v;
        integer idx;
        reg [4:0] acc;
        begin
            acc = 5'd0;
            for (idx = 0; idx < 24; idx = idx + 1) begin
                acc = acc + {{4{1'b0}}, v[idx]};
            end
            calc_popcount = acc;
        end
    endfunction
    wire [4:0] err_weight = calc_popcount(err_diff);
    wire err_det_comb  = (err_diff != 0);
    wire err_corr_comb = err_det_comb && (err_weight <= 5'd2);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            cw_reg          <= 24'b0;
            la_reg          <= 40'b0;
            ext1b_reg       <= 40'b0;
            codeword_out    <= 24'b0;
            data_out        <= 8'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            case (state)
                S_IDLE: begin
                    if (encode_en) begin
                        codeword_out    <= encoded_cw;
                        data_out        <= 8'b0;
                        error_detected  <= 1'b0;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                    end else if (decode_en) begin
                        cw_reg <= codeword_in;
                        la_reg <= 40'b0;
                        state  <= S_C1_A;
                    end
                end
                S_C1_A: begin
                    la_reg <= ext_permuted;
                    state  <= S_C2_A;
                end
                S_C2_A: begin
                    la_reg <= ext_depermuted;
                    state  <= S_C1_B;
                end
                S_C1_B: begin
                    ext1b_reg <= siso_ext_bus;
                    la_reg    <= ext_permuted;
                    state     <= S_C2_B;
                end
                S_C2_B: begin
                    codeword_out    <= 24'b0;
                    data_out        <= dec_data_comb;
                    error_detected  <= err_det_comb;
                    error_corrected <= err_corr_comb;
                    valid_out       <= 1'b1;
                    state           <= S_IDLE;
                end
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
