// Repaired Rate-1/3 Turbo(1+D+D^2, seed=42) codec for DATA_WIDTH=16 (t_bound=2)
// Architecture: Shared Max-Log-MAP SISO multiplexed over 4 half-iterations (CC1->CC2->CC1->CC2)
// Regenerate: python3 src/generate_turbo_repaired_verilog.py

/* verilator lint_off DECLFILENAME */
module turbo_siso_w16 (
    input  wire [79:0] la_bus,
    input  wire [63:0] ls_bus,
    input  wire [63:0] lp_bus,
    output wire [79:0] ext_bus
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
    wire signed [4:0] la_8 = $signed(la_bus[44:40]);
    wire signed [3:0] ls_8 = $signed(ls_bus[35:32]);
    wire signed [3:0] lp_8 = $signed(lp_bus[35:32]);
    wire signed [5:0] lu_8 = {ls_8[3], ls_8[3], ls_8} + {la_8[4], la_8};
    wire signed [5:0] lp6_8 = {lp_8[3], lp_8[3], lp_8};
    wire [7:0] cu0_8 = bit_cost(1'b0, lu_8);
    wire [7:0] cu1_8 = bit_cost(1'b1, lu_8);
    wire [7:0] cp0_8 = bit_cost(1'b0, lp6_8);
    wire [7:0] cp1_8 = bit_cost(1'b1, lp6_8);
    wire signed [4:0] la_9 = $signed(la_bus[49:45]);
    wire signed [3:0] ls_9 = $signed(ls_bus[39:36]);
    wire signed [3:0] lp_9 = $signed(lp_bus[39:36]);
    wire signed [5:0] lu_9 = {ls_9[3], ls_9[3], ls_9} + {la_9[4], la_9};
    wire signed [5:0] lp6_9 = {lp_9[3], lp_9[3], lp_9};
    wire [7:0] cu0_9 = bit_cost(1'b0, lu_9);
    wire [7:0] cu1_9 = bit_cost(1'b1, lu_9);
    wire [7:0] cp0_9 = bit_cost(1'b0, lp6_9);
    wire [7:0] cp1_9 = bit_cost(1'b1, lp6_9);
    wire signed [4:0] la_10 = $signed(la_bus[54:50]);
    wire signed [3:0] ls_10 = $signed(ls_bus[43:40]);
    wire signed [3:0] lp_10 = $signed(lp_bus[43:40]);
    wire signed [5:0] lu_10 = {ls_10[3], ls_10[3], ls_10} + {la_10[4], la_10};
    wire signed [5:0] lp6_10 = {lp_10[3], lp_10[3], lp_10};
    wire [7:0] cu0_10 = bit_cost(1'b0, lu_10);
    wire [7:0] cu1_10 = bit_cost(1'b1, lu_10);
    wire [7:0] cp0_10 = bit_cost(1'b0, lp6_10);
    wire [7:0] cp1_10 = bit_cost(1'b1, lp6_10);
    wire signed [4:0] la_11 = $signed(la_bus[59:55]);
    wire signed [3:0] ls_11 = $signed(ls_bus[47:44]);
    wire signed [3:0] lp_11 = $signed(lp_bus[47:44]);
    wire signed [5:0] lu_11 = {ls_11[3], ls_11[3], ls_11} + {la_11[4], la_11};
    wire signed [5:0] lp6_11 = {lp_11[3], lp_11[3], lp_11};
    wire [7:0] cu0_11 = bit_cost(1'b0, lu_11);
    wire [7:0] cu1_11 = bit_cost(1'b1, lu_11);
    wire [7:0] cp0_11 = bit_cost(1'b0, lp6_11);
    wire [7:0] cp1_11 = bit_cost(1'b1, lp6_11);
    wire signed [4:0] la_12 = $signed(la_bus[64:60]);
    wire signed [3:0] ls_12 = $signed(ls_bus[51:48]);
    wire signed [3:0] lp_12 = $signed(lp_bus[51:48]);
    wire signed [5:0] lu_12 = {ls_12[3], ls_12[3], ls_12} + {la_12[4], la_12};
    wire signed [5:0] lp6_12 = {lp_12[3], lp_12[3], lp_12};
    wire [7:0] cu0_12 = bit_cost(1'b0, lu_12);
    wire [7:0] cu1_12 = bit_cost(1'b1, lu_12);
    wire [7:0] cp0_12 = bit_cost(1'b0, lp6_12);
    wire [7:0] cp1_12 = bit_cost(1'b1, lp6_12);
    wire signed [4:0] la_13 = $signed(la_bus[69:65]);
    wire signed [3:0] ls_13 = $signed(ls_bus[55:52]);
    wire signed [3:0] lp_13 = $signed(lp_bus[55:52]);
    wire signed [5:0] lu_13 = {ls_13[3], ls_13[3], ls_13} + {la_13[4], la_13};
    wire signed [5:0] lp6_13 = {lp_13[3], lp_13[3], lp_13};
    wire [7:0] cu0_13 = bit_cost(1'b0, lu_13);
    wire [7:0] cu1_13 = bit_cost(1'b1, lu_13);
    wire [7:0] cp0_13 = bit_cost(1'b0, lp6_13);
    wire [7:0] cp1_13 = bit_cost(1'b1, lp6_13);
    wire signed [4:0] la_14 = $signed(la_bus[74:70]);
    wire signed [3:0] ls_14 = $signed(ls_bus[59:56]);
    wire signed [3:0] lp_14 = $signed(lp_bus[59:56]);
    wire signed [5:0] lu_14 = {ls_14[3], ls_14[3], ls_14} + {la_14[4], la_14};
    wire signed [5:0] lp6_14 = {lp_14[3], lp_14[3], lp_14};
    wire [7:0] cu0_14 = bit_cost(1'b0, lu_14);
    wire [7:0] cu1_14 = bit_cost(1'b1, lu_14);
    wire [7:0] cp0_14 = bit_cost(1'b0, lp6_14);
    wire [7:0] cp1_14 = bit_cost(1'b1, lp6_14);
    wire signed [4:0] la_15 = $signed(la_bus[79:75]);
    wire signed [3:0] ls_15 = $signed(ls_bus[63:60]);
    wire signed [3:0] lp_15 = $signed(lp_bus[63:60]);
    wire signed [5:0] lu_15 = {ls_15[3], ls_15[3], ls_15} + {la_15[4], la_15};
    wire signed [5:0] lp6_15 = {lp_15[3], lp_15[3], lp_15};
    wire [7:0] cu0_15 = bit_cost(1'b0, lu_15);
    wire [7:0] cu1_15 = bit_cost(1'b1, lu_15);
    wire [7:0] cp0_15 = bit_cost(1'b0, lp6_15);
    wire [7:0] cp1_15 = bit_cost(1'b1, lp6_15);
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
    wire [7:0] a_raw_8_0 = min2(sat_add3(alpha_7_0, cu0_7, cp0_7), sat_add3(alpha_7_2, cu0_7, cp1_7));
    wire [7:0] a_raw_8_1 = min2(sat_add3(alpha_7_0, cu1_7, cp1_7), sat_add3(alpha_7_2, cu1_7, cp0_7));
    wire [7:0] a_raw_8_2 = min2(sat_add3(alpha_7_1, cu0_7, cp1_7), sat_add3(alpha_7_3, cu0_7, cp0_7));
    wire [7:0] a_raw_8_3 = min2(sat_add3(alpha_7_1, cu1_7, cp0_7), sat_add3(alpha_7_3, cu1_7, cp1_7));
    wire [7:0] a_min_8 = min4(a_raw_8_0, a_raw_8_1, a_raw_8_2, a_raw_8_3);
    wire [7:0] alpha_8_0 = a_raw_8_0 - a_min_8;
    wire [7:0] alpha_8_1 = a_raw_8_1 - a_min_8;
    wire [7:0] alpha_8_2 = a_raw_8_2 - a_min_8;
    wire [7:0] alpha_8_3 = a_raw_8_3 - a_min_8;
    wire [7:0] a_raw_9_0 = min2(sat_add3(alpha_8_0, cu0_8, cp0_8), sat_add3(alpha_8_2, cu0_8, cp1_8));
    wire [7:0] a_raw_9_1 = min2(sat_add3(alpha_8_0, cu1_8, cp1_8), sat_add3(alpha_8_2, cu1_8, cp0_8));
    wire [7:0] a_raw_9_2 = min2(sat_add3(alpha_8_1, cu0_8, cp1_8), sat_add3(alpha_8_3, cu0_8, cp0_8));
    wire [7:0] a_raw_9_3 = min2(sat_add3(alpha_8_1, cu1_8, cp0_8), sat_add3(alpha_8_3, cu1_8, cp1_8));
    wire [7:0] a_min_9 = min4(a_raw_9_0, a_raw_9_1, a_raw_9_2, a_raw_9_3);
    wire [7:0] alpha_9_0 = a_raw_9_0 - a_min_9;
    wire [7:0] alpha_9_1 = a_raw_9_1 - a_min_9;
    wire [7:0] alpha_9_2 = a_raw_9_2 - a_min_9;
    wire [7:0] alpha_9_3 = a_raw_9_3 - a_min_9;
    wire [7:0] a_raw_10_0 = min2(sat_add3(alpha_9_0, cu0_9, cp0_9), sat_add3(alpha_9_2, cu0_9, cp1_9));
    wire [7:0] a_raw_10_1 = min2(sat_add3(alpha_9_0, cu1_9, cp1_9), sat_add3(alpha_9_2, cu1_9, cp0_9));
    wire [7:0] a_raw_10_2 = min2(sat_add3(alpha_9_1, cu0_9, cp1_9), sat_add3(alpha_9_3, cu0_9, cp0_9));
    wire [7:0] a_raw_10_3 = min2(sat_add3(alpha_9_1, cu1_9, cp0_9), sat_add3(alpha_9_3, cu1_9, cp1_9));
    wire [7:0] a_min_10 = min4(a_raw_10_0, a_raw_10_1, a_raw_10_2, a_raw_10_3);
    wire [7:0] alpha_10_0 = a_raw_10_0 - a_min_10;
    wire [7:0] alpha_10_1 = a_raw_10_1 - a_min_10;
    wire [7:0] alpha_10_2 = a_raw_10_2 - a_min_10;
    wire [7:0] alpha_10_3 = a_raw_10_3 - a_min_10;
    wire [7:0] a_raw_11_0 = min2(sat_add3(alpha_10_0, cu0_10, cp0_10), sat_add3(alpha_10_2, cu0_10, cp1_10));
    wire [7:0] a_raw_11_1 = min2(sat_add3(alpha_10_0, cu1_10, cp1_10), sat_add3(alpha_10_2, cu1_10, cp0_10));
    wire [7:0] a_raw_11_2 = min2(sat_add3(alpha_10_1, cu0_10, cp1_10), sat_add3(alpha_10_3, cu0_10, cp0_10));
    wire [7:0] a_raw_11_3 = min2(sat_add3(alpha_10_1, cu1_10, cp0_10), sat_add3(alpha_10_3, cu1_10, cp1_10));
    wire [7:0] a_min_11 = min4(a_raw_11_0, a_raw_11_1, a_raw_11_2, a_raw_11_3);
    wire [7:0] alpha_11_0 = a_raw_11_0 - a_min_11;
    wire [7:0] alpha_11_1 = a_raw_11_1 - a_min_11;
    wire [7:0] alpha_11_2 = a_raw_11_2 - a_min_11;
    wire [7:0] alpha_11_3 = a_raw_11_3 - a_min_11;
    wire [7:0] a_raw_12_0 = min2(sat_add3(alpha_11_0, cu0_11, cp0_11), sat_add3(alpha_11_2, cu0_11, cp1_11));
    wire [7:0] a_raw_12_1 = min2(sat_add3(alpha_11_0, cu1_11, cp1_11), sat_add3(alpha_11_2, cu1_11, cp0_11));
    wire [7:0] a_raw_12_2 = min2(sat_add3(alpha_11_1, cu0_11, cp1_11), sat_add3(alpha_11_3, cu0_11, cp0_11));
    wire [7:0] a_raw_12_3 = min2(sat_add3(alpha_11_1, cu1_11, cp0_11), sat_add3(alpha_11_3, cu1_11, cp1_11));
    wire [7:0] a_min_12 = min4(a_raw_12_0, a_raw_12_1, a_raw_12_2, a_raw_12_3);
    wire [7:0] alpha_12_0 = a_raw_12_0 - a_min_12;
    wire [7:0] alpha_12_1 = a_raw_12_1 - a_min_12;
    wire [7:0] alpha_12_2 = a_raw_12_2 - a_min_12;
    wire [7:0] alpha_12_3 = a_raw_12_3 - a_min_12;
    wire [7:0] a_raw_13_0 = min2(sat_add3(alpha_12_0, cu0_12, cp0_12), sat_add3(alpha_12_2, cu0_12, cp1_12));
    wire [7:0] a_raw_13_1 = min2(sat_add3(alpha_12_0, cu1_12, cp1_12), sat_add3(alpha_12_2, cu1_12, cp0_12));
    wire [7:0] a_raw_13_2 = min2(sat_add3(alpha_12_1, cu0_12, cp1_12), sat_add3(alpha_12_3, cu0_12, cp0_12));
    wire [7:0] a_raw_13_3 = min2(sat_add3(alpha_12_1, cu1_12, cp0_12), sat_add3(alpha_12_3, cu1_12, cp1_12));
    wire [7:0] a_min_13 = min4(a_raw_13_0, a_raw_13_1, a_raw_13_2, a_raw_13_3);
    wire [7:0] alpha_13_0 = a_raw_13_0 - a_min_13;
    wire [7:0] alpha_13_1 = a_raw_13_1 - a_min_13;
    wire [7:0] alpha_13_2 = a_raw_13_2 - a_min_13;
    wire [7:0] alpha_13_3 = a_raw_13_3 - a_min_13;
    wire [7:0] a_raw_14_0 = min2(sat_add3(alpha_13_0, cu0_13, cp0_13), sat_add3(alpha_13_2, cu0_13, cp1_13));
    wire [7:0] a_raw_14_1 = min2(sat_add3(alpha_13_0, cu1_13, cp1_13), sat_add3(alpha_13_2, cu1_13, cp0_13));
    wire [7:0] a_raw_14_2 = min2(sat_add3(alpha_13_1, cu0_13, cp1_13), sat_add3(alpha_13_3, cu0_13, cp0_13));
    wire [7:0] a_raw_14_3 = min2(sat_add3(alpha_13_1, cu1_13, cp0_13), sat_add3(alpha_13_3, cu1_13, cp1_13));
    wire [7:0] a_min_14 = min4(a_raw_14_0, a_raw_14_1, a_raw_14_2, a_raw_14_3);
    wire [7:0] alpha_14_0 = a_raw_14_0 - a_min_14;
    wire [7:0] alpha_14_1 = a_raw_14_1 - a_min_14;
    wire [7:0] alpha_14_2 = a_raw_14_2 - a_min_14;
    wire [7:0] alpha_14_3 = a_raw_14_3 - a_min_14;
    wire [7:0] a_raw_15_0 = min2(sat_add3(alpha_14_0, cu0_14, cp0_14), sat_add3(alpha_14_2, cu0_14, cp1_14));
    wire [7:0] a_raw_15_1 = min2(sat_add3(alpha_14_0, cu1_14, cp1_14), sat_add3(alpha_14_2, cu1_14, cp0_14));
    wire [7:0] a_raw_15_2 = min2(sat_add3(alpha_14_1, cu0_14, cp1_14), sat_add3(alpha_14_3, cu0_14, cp0_14));
    wire [7:0] a_raw_15_3 = min2(sat_add3(alpha_14_1, cu1_14, cp0_14), sat_add3(alpha_14_3, cu1_14, cp1_14));
    wire [7:0] a_min_15 = min4(a_raw_15_0, a_raw_15_1, a_raw_15_2, a_raw_15_3);
    wire [7:0] alpha_15_0 = a_raw_15_0 - a_min_15;
    wire [7:0] alpha_15_1 = a_raw_15_1 - a_min_15;
    wire [7:0] alpha_15_2 = a_raw_15_2 - a_min_15;
    wire [7:0] alpha_15_3 = a_raw_15_3 - a_min_15;
    wire [7:0] beta_16_0 = 8'd0;
    wire [7:0] beta_16_1 = 8'd0;
    wire [7:0] beta_16_2 = 8'd0;
    wire [7:0] beta_16_3 = 8'd0;
    wire [7:0] b_raw_15_0 = min2(sat_add3(beta_16_0, cu0_15, cp0_15), sat_add3(beta_16_1, cu1_15, cp1_15));
    wire [7:0] b_raw_15_1 = min2(sat_add3(beta_16_2, cu0_15, cp1_15), sat_add3(beta_16_3, cu1_15, cp0_15));
    wire [7:0] b_raw_15_2 = min2(sat_add3(beta_16_0, cu0_15, cp1_15), sat_add3(beta_16_1, cu1_15, cp0_15));
    wire [7:0] b_raw_15_3 = min2(sat_add3(beta_16_2, cu0_15, cp0_15), sat_add3(beta_16_3, cu1_15, cp1_15));
    wire [7:0] b_min_15 = min4(b_raw_15_0, b_raw_15_1, b_raw_15_2, b_raw_15_3);
    wire [7:0] beta_15_0 = b_raw_15_0 - b_min_15;
    wire [7:0] beta_15_1 = b_raw_15_1 - b_min_15;
    wire [7:0] beta_15_2 = b_raw_15_2 - b_min_15;
    wire [7:0] beta_15_3 = b_raw_15_3 - b_min_15;
    wire [7:0] b_raw_14_0 = min2(sat_add3(beta_15_0, cu0_14, cp0_14), sat_add3(beta_15_1, cu1_14, cp1_14));
    wire [7:0] b_raw_14_1 = min2(sat_add3(beta_15_2, cu0_14, cp1_14), sat_add3(beta_15_3, cu1_14, cp0_14));
    wire [7:0] b_raw_14_2 = min2(sat_add3(beta_15_0, cu0_14, cp1_14), sat_add3(beta_15_1, cu1_14, cp0_14));
    wire [7:0] b_raw_14_3 = min2(sat_add3(beta_15_2, cu0_14, cp0_14), sat_add3(beta_15_3, cu1_14, cp1_14));
    wire [7:0] b_min_14 = min4(b_raw_14_0, b_raw_14_1, b_raw_14_2, b_raw_14_3);
    wire [7:0] beta_14_0 = b_raw_14_0 - b_min_14;
    wire [7:0] beta_14_1 = b_raw_14_1 - b_min_14;
    wire [7:0] beta_14_2 = b_raw_14_2 - b_min_14;
    wire [7:0] beta_14_3 = b_raw_14_3 - b_min_14;
    wire [7:0] b_raw_13_0 = min2(sat_add3(beta_14_0, cu0_13, cp0_13), sat_add3(beta_14_1, cu1_13, cp1_13));
    wire [7:0] b_raw_13_1 = min2(sat_add3(beta_14_2, cu0_13, cp1_13), sat_add3(beta_14_3, cu1_13, cp0_13));
    wire [7:0] b_raw_13_2 = min2(sat_add3(beta_14_0, cu0_13, cp1_13), sat_add3(beta_14_1, cu1_13, cp0_13));
    wire [7:0] b_raw_13_3 = min2(sat_add3(beta_14_2, cu0_13, cp0_13), sat_add3(beta_14_3, cu1_13, cp1_13));
    wire [7:0] b_min_13 = min4(b_raw_13_0, b_raw_13_1, b_raw_13_2, b_raw_13_3);
    wire [7:0] beta_13_0 = b_raw_13_0 - b_min_13;
    wire [7:0] beta_13_1 = b_raw_13_1 - b_min_13;
    wire [7:0] beta_13_2 = b_raw_13_2 - b_min_13;
    wire [7:0] beta_13_3 = b_raw_13_3 - b_min_13;
    wire [7:0] b_raw_12_0 = min2(sat_add3(beta_13_0, cu0_12, cp0_12), sat_add3(beta_13_1, cu1_12, cp1_12));
    wire [7:0] b_raw_12_1 = min2(sat_add3(beta_13_2, cu0_12, cp1_12), sat_add3(beta_13_3, cu1_12, cp0_12));
    wire [7:0] b_raw_12_2 = min2(sat_add3(beta_13_0, cu0_12, cp1_12), sat_add3(beta_13_1, cu1_12, cp0_12));
    wire [7:0] b_raw_12_3 = min2(sat_add3(beta_13_2, cu0_12, cp0_12), sat_add3(beta_13_3, cu1_12, cp1_12));
    wire [7:0] b_min_12 = min4(b_raw_12_0, b_raw_12_1, b_raw_12_2, b_raw_12_3);
    wire [7:0] beta_12_0 = b_raw_12_0 - b_min_12;
    wire [7:0] beta_12_1 = b_raw_12_1 - b_min_12;
    wire [7:0] beta_12_2 = b_raw_12_2 - b_min_12;
    wire [7:0] beta_12_3 = b_raw_12_3 - b_min_12;
    wire [7:0] b_raw_11_0 = min2(sat_add3(beta_12_0, cu0_11, cp0_11), sat_add3(beta_12_1, cu1_11, cp1_11));
    wire [7:0] b_raw_11_1 = min2(sat_add3(beta_12_2, cu0_11, cp1_11), sat_add3(beta_12_3, cu1_11, cp0_11));
    wire [7:0] b_raw_11_2 = min2(sat_add3(beta_12_0, cu0_11, cp1_11), sat_add3(beta_12_1, cu1_11, cp0_11));
    wire [7:0] b_raw_11_3 = min2(sat_add3(beta_12_2, cu0_11, cp0_11), sat_add3(beta_12_3, cu1_11, cp1_11));
    wire [7:0] b_min_11 = min4(b_raw_11_0, b_raw_11_1, b_raw_11_2, b_raw_11_3);
    wire [7:0] beta_11_0 = b_raw_11_0 - b_min_11;
    wire [7:0] beta_11_1 = b_raw_11_1 - b_min_11;
    wire [7:0] beta_11_2 = b_raw_11_2 - b_min_11;
    wire [7:0] beta_11_3 = b_raw_11_3 - b_min_11;
    wire [7:0] b_raw_10_0 = min2(sat_add3(beta_11_0, cu0_10, cp0_10), sat_add3(beta_11_1, cu1_10, cp1_10));
    wire [7:0] b_raw_10_1 = min2(sat_add3(beta_11_2, cu0_10, cp1_10), sat_add3(beta_11_3, cu1_10, cp0_10));
    wire [7:0] b_raw_10_2 = min2(sat_add3(beta_11_0, cu0_10, cp1_10), sat_add3(beta_11_1, cu1_10, cp0_10));
    wire [7:0] b_raw_10_3 = min2(sat_add3(beta_11_2, cu0_10, cp0_10), sat_add3(beta_11_3, cu1_10, cp1_10));
    wire [7:0] b_min_10 = min4(b_raw_10_0, b_raw_10_1, b_raw_10_2, b_raw_10_3);
    wire [7:0] beta_10_0 = b_raw_10_0 - b_min_10;
    wire [7:0] beta_10_1 = b_raw_10_1 - b_min_10;
    wire [7:0] beta_10_2 = b_raw_10_2 - b_min_10;
    wire [7:0] beta_10_3 = b_raw_10_3 - b_min_10;
    wire [7:0] b_raw_9_0 = min2(sat_add3(beta_10_0, cu0_9, cp0_9), sat_add3(beta_10_1, cu1_9, cp1_9));
    wire [7:0] b_raw_9_1 = min2(sat_add3(beta_10_2, cu0_9, cp1_9), sat_add3(beta_10_3, cu1_9, cp0_9));
    wire [7:0] b_raw_9_2 = min2(sat_add3(beta_10_0, cu0_9, cp1_9), sat_add3(beta_10_1, cu1_9, cp0_9));
    wire [7:0] b_raw_9_3 = min2(sat_add3(beta_10_2, cu0_9, cp0_9), sat_add3(beta_10_3, cu1_9, cp1_9));
    wire [7:0] b_min_9 = min4(b_raw_9_0, b_raw_9_1, b_raw_9_2, b_raw_9_3);
    wire [7:0] beta_9_0 = b_raw_9_0 - b_min_9;
    wire [7:0] beta_9_1 = b_raw_9_1 - b_min_9;
    wire [7:0] beta_9_2 = b_raw_9_2 - b_min_9;
    wire [7:0] beta_9_3 = b_raw_9_3 - b_min_9;
    wire [7:0] b_raw_8_0 = min2(sat_add3(beta_9_0, cu0_8, cp0_8), sat_add3(beta_9_1, cu1_8, cp1_8));
    wire [7:0] b_raw_8_1 = min2(sat_add3(beta_9_2, cu0_8, cp1_8), sat_add3(beta_9_3, cu1_8, cp0_8));
    wire [7:0] b_raw_8_2 = min2(sat_add3(beta_9_0, cu0_8, cp1_8), sat_add3(beta_9_1, cu1_8, cp0_8));
    wire [7:0] b_raw_8_3 = min2(sat_add3(beta_9_2, cu0_8, cp0_8), sat_add3(beta_9_3, cu1_8, cp1_8));
    wire [7:0] b_min_8 = min4(b_raw_8_0, b_raw_8_1, b_raw_8_2, b_raw_8_3);
    wire [7:0] beta_8_0 = b_raw_8_0 - b_min_8;
    wire [7:0] beta_8_1 = b_raw_8_1 - b_min_8;
    wire [7:0] beta_8_2 = b_raw_8_2 - b_min_8;
    wire [7:0] beta_8_3 = b_raw_8_3 - b_min_8;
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
    wire [7:0] m0_8 = min4(sat_add3(alpha_8_0, cp0_8, beta_9_0), sat_add3(alpha_8_1, cp1_8, beta_9_2), sat_add3(alpha_8_2, cp1_8, beta_9_0), sat_add3(alpha_8_3, cp0_8, beta_9_2));
    wire [7:0] m1_8 = min4(sat_add3(alpha_8_0, cp1_8, beta_9_1), sat_add3(alpha_8_1, cp0_8, beta_9_3), sat_add3(alpha_8_2, cp0_8, beta_9_1), sat_add3(alpha_8_3, cp1_8, beta_9_3));
    wire signed [4:0] ext_8 = clamp_ext(m1_8, m0_8);
    assign ext_bus[44:40] = ext_8;
    wire [7:0] m0_9 = min4(sat_add3(alpha_9_0, cp0_9, beta_10_0), sat_add3(alpha_9_1, cp1_9, beta_10_2), sat_add3(alpha_9_2, cp1_9, beta_10_0), sat_add3(alpha_9_3, cp0_9, beta_10_2));
    wire [7:0] m1_9 = min4(sat_add3(alpha_9_0, cp1_9, beta_10_1), sat_add3(alpha_9_1, cp0_9, beta_10_3), sat_add3(alpha_9_2, cp0_9, beta_10_1), sat_add3(alpha_9_3, cp1_9, beta_10_3));
    wire signed [4:0] ext_9 = clamp_ext(m1_9, m0_9);
    assign ext_bus[49:45] = ext_9;
    wire [7:0] m0_10 = min4(sat_add3(alpha_10_0, cp0_10, beta_11_0), sat_add3(alpha_10_1, cp1_10, beta_11_2), sat_add3(alpha_10_2, cp1_10, beta_11_0), sat_add3(alpha_10_3, cp0_10, beta_11_2));
    wire [7:0] m1_10 = min4(sat_add3(alpha_10_0, cp1_10, beta_11_1), sat_add3(alpha_10_1, cp0_10, beta_11_3), sat_add3(alpha_10_2, cp0_10, beta_11_1), sat_add3(alpha_10_3, cp1_10, beta_11_3));
    wire signed [4:0] ext_10 = clamp_ext(m1_10, m0_10);
    assign ext_bus[54:50] = ext_10;
    wire [7:0] m0_11 = min4(sat_add3(alpha_11_0, cp0_11, beta_12_0), sat_add3(alpha_11_1, cp1_11, beta_12_2), sat_add3(alpha_11_2, cp1_11, beta_12_0), sat_add3(alpha_11_3, cp0_11, beta_12_2));
    wire [7:0] m1_11 = min4(sat_add3(alpha_11_0, cp1_11, beta_12_1), sat_add3(alpha_11_1, cp0_11, beta_12_3), sat_add3(alpha_11_2, cp0_11, beta_12_1), sat_add3(alpha_11_3, cp1_11, beta_12_3));
    wire signed [4:0] ext_11 = clamp_ext(m1_11, m0_11);
    assign ext_bus[59:55] = ext_11;
    wire [7:0] m0_12 = min4(sat_add3(alpha_12_0, cp0_12, beta_13_0), sat_add3(alpha_12_1, cp1_12, beta_13_2), sat_add3(alpha_12_2, cp1_12, beta_13_0), sat_add3(alpha_12_3, cp0_12, beta_13_2));
    wire [7:0] m1_12 = min4(sat_add3(alpha_12_0, cp1_12, beta_13_1), sat_add3(alpha_12_1, cp0_12, beta_13_3), sat_add3(alpha_12_2, cp0_12, beta_13_1), sat_add3(alpha_12_3, cp1_12, beta_13_3));
    wire signed [4:0] ext_12 = clamp_ext(m1_12, m0_12);
    assign ext_bus[64:60] = ext_12;
    wire [7:0] m0_13 = min4(sat_add3(alpha_13_0, cp0_13, beta_14_0), sat_add3(alpha_13_1, cp1_13, beta_14_2), sat_add3(alpha_13_2, cp1_13, beta_14_0), sat_add3(alpha_13_3, cp0_13, beta_14_2));
    wire [7:0] m1_13 = min4(sat_add3(alpha_13_0, cp1_13, beta_14_1), sat_add3(alpha_13_1, cp0_13, beta_14_3), sat_add3(alpha_13_2, cp0_13, beta_14_1), sat_add3(alpha_13_3, cp1_13, beta_14_3));
    wire signed [4:0] ext_13 = clamp_ext(m1_13, m0_13);
    assign ext_bus[69:65] = ext_13;
    wire [7:0] m0_14 = min4(sat_add3(alpha_14_0, cp0_14, beta_15_0), sat_add3(alpha_14_1, cp1_14, beta_15_2), sat_add3(alpha_14_2, cp1_14, beta_15_0), sat_add3(alpha_14_3, cp0_14, beta_15_2));
    wire [7:0] m1_14 = min4(sat_add3(alpha_14_0, cp1_14, beta_15_1), sat_add3(alpha_14_1, cp0_14, beta_15_3), sat_add3(alpha_14_2, cp0_14, beta_15_1), sat_add3(alpha_14_3, cp1_14, beta_15_3));
    wire signed [4:0] ext_14 = clamp_ext(m1_14, m0_14);
    assign ext_bus[74:70] = ext_14;
    wire [7:0] m0_15 = min4(sat_add3(alpha_15_0, cp0_15, beta_16_0), sat_add3(alpha_15_1, cp1_15, beta_16_2), sat_add3(alpha_15_2, cp1_15, beta_16_0), sat_add3(alpha_15_3, cp0_15, beta_16_2));
    wire [7:0] m1_15 = min4(sat_add3(alpha_15_0, cp1_15, beta_16_1), sat_add3(alpha_15_1, cp0_15, beta_16_3), sat_add3(alpha_15_2, cp0_15, beta_16_1), sat_add3(alpha_15_3, cp1_15, beta_16_3));
    wire signed [4:0] ext_15 = clamp_ext(m1_15, m0_15);
    assign ext_bus[79:75] = ext_15;
endmodule
/* verilator lint_on DECLFILENAME */

module turbo_ecc_w16 (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            encode_en,
    input  wire            decode_en,
    input  wire [15:0]    data_in,
    input  wire [47:0]    codeword_in,
    output reg  [47:0]    codeword_out,
    output reg  [15:0]    data_out,
    output reg             error_detected,
    output reg             error_corrected,
    output reg             valid_out
);
    // Combinational Encoder
    wire [15:0] enc_inter;
    assign enc_inter[7] = data_in[0];
    assign enc_inter[9] = data_in[1];
    assign enc_inter[5] = data_in[2];
    assign enc_inter[6] = data_in[3];
    assign enc_inter[14] = data_in[4];
    assign enc_inter[10] = data_in[5];
    assign enc_inter[12] = data_in[6];
    assign enc_inter[8] = data_in[7];
    assign enc_inter[1] = data_in[8];
    assign enc_inter[2] = data_in[9];
    assign enc_inter[13] = data_in[10];
    assign enc_inter[15] = data_in[11];
    assign enc_inter[4] = data_in[12];
    assign enc_inter[11] = data_in[13];
    assign enc_inter[0] = data_in[14];
    assign enc_inter[3] = data_in[15];
    wire [15:0] enc_par1;
    assign enc_par1[0] = data_in[0] ^ 1'b0 ^ 1'b0;
    assign enc_par1[1] = data_in[1] ^ data_in[0] ^ 1'b0;
    assign enc_par1[2] = data_in[2] ^ data_in[1] ^ data_in[0];
    assign enc_par1[3] = data_in[3] ^ data_in[2] ^ data_in[1];
    assign enc_par1[4] = data_in[4] ^ data_in[3] ^ data_in[2];
    assign enc_par1[5] = data_in[5] ^ data_in[4] ^ data_in[3];
    assign enc_par1[6] = data_in[6] ^ data_in[5] ^ data_in[4];
    assign enc_par1[7] = data_in[7] ^ data_in[6] ^ data_in[5];
    assign enc_par1[8] = data_in[8] ^ data_in[7] ^ data_in[6];
    assign enc_par1[9] = data_in[9] ^ data_in[8] ^ data_in[7];
    assign enc_par1[10] = data_in[10] ^ data_in[9] ^ data_in[8];
    assign enc_par1[11] = data_in[11] ^ data_in[10] ^ data_in[9];
    assign enc_par1[12] = data_in[12] ^ data_in[11] ^ data_in[10];
    assign enc_par1[13] = data_in[13] ^ data_in[12] ^ data_in[11];
    assign enc_par1[14] = data_in[14] ^ data_in[13] ^ data_in[12];
    assign enc_par1[15] = data_in[15] ^ data_in[14] ^ data_in[13];
    wire [15:0] enc_par2;
    assign enc_par2[0] = enc_inter[0] ^ 1'b0 ^ 1'b0;
    assign enc_par2[1] = enc_inter[1] ^ enc_inter[0] ^ 1'b0;
    assign enc_par2[2] = enc_inter[2] ^ enc_inter[1] ^ enc_inter[0];
    assign enc_par2[3] = enc_inter[3] ^ enc_inter[2] ^ enc_inter[1];
    assign enc_par2[4] = enc_inter[4] ^ enc_inter[3] ^ enc_inter[2];
    assign enc_par2[5] = enc_inter[5] ^ enc_inter[4] ^ enc_inter[3];
    assign enc_par2[6] = enc_inter[6] ^ enc_inter[5] ^ enc_inter[4];
    assign enc_par2[7] = enc_inter[7] ^ enc_inter[6] ^ enc_inter[5];
    assign enc_par2[8] = enc_inter[8] ^ enc_inter[7] ^ enc_inter[6];
    assign enc_par2[9] = enc_inter[9] ^ enc_inter[8] ^ enc_inter[7];
    assign enc_par2[10] = enc_inter[10] ^ enc_inter[9] ^ enc_inter[8];
    assign enc_par2[11] = enc_inter[11] ^ enc_inter[10] ^ enc_inter[9];
    assign enc_par2[12] = enc_inter[12] ^ enc_inter[11] ^ enc_inter[10];
    assign enc_par2[13] = enc_inter[13] ^ enc_inter[12] ^ enc_inter[11];
    assign enc_par2[14] = enc_inter[14] ^ enc_inter[13] ^ enc_inter[12];
    assign enc_par2[15] = enc_inter[15] ^ enc_inter[14] ^ enc_inter[13];
    wire [47:0] encoded_cw = {enc_par2, enc_par1, data_in};

    localparam [2:0] S_IDLE = 3'd0, S_C1_A = 3'd1, S_C2_A = 3'd2, S_C1_B = 3'd3, S_C2_B = 3'd4;
    reg [2:0] state;
    reg [47:0] cw_reg;
    reg [79:0] la_reg;
    reg [79:0] ext1b_reg;

    // Channel LLRs from latched codeword_in (+/-4)
    wire [63:0] ls1_bus;
    wire [63:0] lp1_bus;
    wire [63:0] ls2_bus;
    wire [63:0] lp2_bus;
    assign ls1_bus[3:0] = cw_reg[0] ? -4'sd4 : 4'sd4;
    assign lp1_bus[3:0] = cw_reg[16] ? -4'sd4 : 4'sd4;
    assign lp2_bus[3:0] = cw_reg[32] ? -4'sd4 : 4'sd4;
    assign ls1_bus[7:4] = cw_reg[1] ? -4'sd4 : 4'sd4;
    assign lp1_bus[7:4] = cw_reg[17] ? -4'sd4 : 4'sd4;
    assign lp2_bus[7:4] = cw_reg[33] ? -4'sd4 : 4'sd4;
    assign ls1_bus[11:8] = cw_reg[2] ? -4'sd4 : 4'sd4;
    assign lp1_bus[11:8] = cw_reg[18] ? -4'sd4 : 4'sd4;
    assign lp2_bus[11:8] = cw_reg[34] ? -4'sd4 : 4'sd4;
    assign ls1_bus[15:12] = cw_reg[3] ? -4'sd4 : 4'sd4;
    assign lp1_bus[15:12] = cw_reg[19] ? -4'sd4 : 4'sd4;
    assign lp2_bus[15:12] = cw_reg[35] ? -4'sd4 : 4'sd4;
    assign ls1_bus[19:16] = cw_reg[4] ? -4'sd4 : 4'sd4;
    assign lp1_bus[19:16] = cw_reg[20] ? -4'sd4 : 4'sd4;
    assign lp2_bus[19:16] = cw_reg[36] ? -4'sd4 : 4'sd4;
    assign ls1_bus[23:20] = cw_reg[5] ? -4'sd4 : 4'sd4;
    assign lp1_bus[23:20] = cw_reg[21] ? -4'sd4 : 4'sd4;
    assign lp2_bus[23:20] = cw_reg[37] ? -4'sd4 : 4'sd4;
    assign ls1_bus[27:24] = cw_reg[6] ? -4'sd4 : 4'sd4;
    assign lp1_bus[27:24] = cw_reg[22] ? -4'sd4 : 4'sd4;
    assign lp2_bus[27:24] = cw_reg[38] ? -4'sd4 : 4'sd4;
    assign ls1_bus[31:28] = cw_reg[7] ? -4'sd4 : 4'sd4;
    assign lp1_bus[31:28] = cw_reg[23] ? -4'sd4 : 4'sd4;
    assign lp2_bus[31:28] = cw_reg[39] ? -4'sd4 : 4'sd4;
    assign ls1_bus[35:32] = cw_reg[8] ? -4'sd4 : 4'sd4;
    assign lp1_bus[35:32] = cw_reg[24] ? -4'sd4 : 4'sd4;
    assign lp2_bus[35:32] = cw_reg[40] ? -4'sd4 : 4'sd4;
    assign ls1_bus[39:36] = cw_reg[9] ? -4'sd4 : 4'sd4;
    assign lp1_bus[39:36] = cw_reg[25] ? -4'sd4 : 4'sd4;
    assign lp2_bus[39:36] = cw_reg[41] ? -4'sd4 : 4'sd4;
    assign ls1_bus[43:40] = cw_reg[10] ? -4'sd4 : 4'sd4;
    assign lp1_bus[43:40] = cw_reg[26] ? -4'sd4 : 4'sd4;
    assign lp2_bus[43:40] = cw_reg[42] ? -4'sd4 : 4'sd4;
    assign ls1_bus[47:44] = cw_reg[11] ? -4'sd4 : 4'sd4;
    assign lp1_bus[47:44] = cw_reg[27] ? -4'sd4 : 4'sd4;
    assign lp2_bus[47:44] = cw_reg[43] ? -4'sd4 : 4'sd4;
    assign ls1_bus[51:48] = cw_reg[12] ? -4'sd4 : 4'sd4;
    assign lp1_bus[51:48] = cw_reg[28] ? -4'sd4 : 4'sd4;
    assign lp2_bus[51:48] = cw_reg[44] ? -4'sd4 : 4'sd4;
    assign ls1_bus[55:52] = cw_reg[13] ? -4'sd4 : 4'sd4;
    assign lp1_bus[55:52] = cw_reg[29] ? -4'sd4 : 4'sd4;
    assign lp2_bus[55:52] = cw_reg[45] ? -4'sd4 : 4'sd4;
    assign ls1_bus[59:56] = cw_reg[14] ? -4'sd4 : 4'sd4;
    assign lp1_bus[59:56] = cw_reg[30] ? -4'sd4 : 4'sd4;
    assign lp2_bus[59:56] = cw_reg[46] ? -4'sd4 : 4'sd4;
    assign ls1_bus[63:60] = cw_reg[15] ? -4'sd4 : 4'sd4;
    assign lp1_bus[63:60] = cw_reg[31] ? -4'sd4 : 4'sd4;
    assign lp2_bus[63:60] = cw_reg[47] ? -4'sd4 : 4'sd4;
    assign ls2_bus[31:28] = ls1_bus[3:0];
    assign ls2_bus[39:36] = ls1_bus[7:4];
    assign ls2_bus[23:20] = ls1_bus[11:8];
    assign ls2_bus[27:24] = ls1_bus[15:12];
    assign ls2_bus[59:56] = ls1_bus[19:16];
    assign ls2_bus[43:40] = ls1_bus[23:20];
    assign ls2_bus[51:48] = ls1_bus[27:24];
    assign ls2_bus[35:32] = ls1_bus[31:28];
    assign ls2_bus[7:4] = ls1_bus[35:32];
    assign ls2_bus[11:8] = ls1_bus[39:36];
    assign ls2_bus[55:52] = ls1_bus[43:40];
    assign ls2_bus[63:60] = ls1_bus[47:44];
    assign ls2_bus[19:16] = ls1_bus[51:48];
    assign ls2_bus[47:44] = ls1_bus[55:52];
    assign ls2_bus[3:0] = ls1_bus[59:56];
    assign ls2_bus[15:12] = ls1_bus[63:60];

    wire is_cc2 = (state == S_C2_A) || (state == S_C2_B);
    wire [63:0] active_ls = is_cc2 ? ls2_bus : ls1_bus;
    wire [63:0] active_lp = is_cc2 ? lp2_bus : lp1_bus;
    wire [79:0] siso_ext_bus;

    turbo_siso_w16 u_siso (
        .la_bus(la_reg),
        .ls_bus(active_ls),
        .lp_bus(active_lp),
        .ext_bus(siso_ext_bus)
    );

    // Permute and depermute extrinsic vectors
    wire [79:0] ext_permuted;
    wire [79:0] ext_depermuted;
    assign ext_permuted[39:35] = siso_ext_bus[4:0];
    assign ext_depermuted[4:0] = siso_ext_bus[39:35];
    assign ext_permuted[49:45] = siso_ext_bus[9:5];
    assign ext_depermuted[9:5] = siso_ext_bus[49:45];
    assign ext_permuted[29:25] = siso_ext_bus[14:10];
    assign ext_depermuted[14:10] = siso_ext_bus[29:25];
    assign ext_permuted[34:30] = siso_ext_bus[19:15];
    assign ext_depermuted[19:15] = siso_ext_bus[34:30];
    assign ext_permuted[74:70] = siso_ext_bus[24:20];
    assign ext_depermuted[24:20] = siso_ext_bus[74:70];
    assign ext_permuted[54:50] = siso_ext_bus[29:25];
    assign ext_depermuted[29:25] = siso_ext_bus[54:50];
    assign ext_permuted[64:60] = siso_ext_bus[34:30];
    assign ext_depermuted[34:30] = siso_ext_bus[64:60];
    assign ext_permuted[44:40] = siso_ext_bus[39:35];
    assign ext_depermuted[39:35] = siso_ext_bus[44:40];
    assign ext_permuted[9:5] = siso_ext_bus[44:40];
    assign ext_depermuted[44:40] = siso_ext_bus[9:5];
    assign ext_permuted[14:10] = siso_ext_bus[49:45];
    assign ext_depermuted[49:45] = siso_ext_bus[14:10];
    assign ext_permuted[69:65] = siso_ext_bus[54:50];
    assign ext_depermuted[54:50] = siso_ext_bus[69:65];
    assign ext_permuted[79:75] = siso_ext_bus[59:55];
    assign ext_depermuted[59:55] = siso_ext_bus[79:75];
    assign ext_permuted[24:20] = siso_ext_bus[64:60];
    assign ext_depermuted[64:60] = siso_ext_bus[24:20];
    assign ext_permuted[59:55] = siso_ext_bus[69:65];
    assign ext_depermuted[69:65] = siso_ext_bus[59:55];
    assign ext_permuted[4:0] = siso_ext_bus[74:70];
    assign ext_depermuted[74:70] = siso_ext_bus[4:0];
    assign ext_permuted[19:15] = siso_ext_bus[79:75];
    assign ext_depermuted[79:75] = siso_ext_bus[19:15];

    // Final LLR hard decision and combinational re-encode flags (computed in S_C2_B)
    wire [15:0] dec_data_comb;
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
    wire signed [3:0] final_ls_8 = $signed(ls1_bus[35:32]);
    wire signed [4:0] final_ext1_8 = $signed(ext1b_reg[44:40]);
    wire signed [4:0] final_ext2_8 = $signed(ext_depermuted[44:40]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_8 = {final_ls_8[3], final_ls_8[3], final_ls_8} + {final_ext1_8[4], final_ext1_8} + {final_ext2_8[4], final_ext2_8};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[8] = l_tot_8[5];
    wire signed [3:0] final_ls_9 = $signed(ls1_bus[39:36]);
    wire signed [4:0] final_ext1_9 = $signed(ext1b_reg[49:45]);
    wire signed [4:0] final_ext2_9 = $signed(ext_depermuted[49:45]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_9 = {final_ls_9[3], final_ls_9[3], final_ls_9} + {final_ext1_9[4], final_ext1_9} + {final_ext2_9[4], final_ext2_9};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[9] = l_tot_9[5];
    wire signed [3:0] final_ls_10 = $signed(ls1_bus[43:40]);
    wire signed [4:0] final_ext1_10 = $signed(ext1b_reg[54:50]);
    wire signed [4:0] final_ext2_10 = $signed(ext_depermuted[54:50]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_10 = {final_ls_10[3], final_ls_10[3], final_ls_10} + {final_ext1_10[4], final_ext1_10} + {final_ext2_10[4], final_ext2_10};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[10] = l_tot_10[5];
    wire signed [3:0] final_ls_11 = $signed(ls1_bus[47:44]);
    wire signed [4:0] final_ext1_11 = $signed(ext1b_reg[59:55]);
    wire signed [4:0] final_ext2_11 = $signed(ext_depermuted[59:55]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_11 = {final_ls_11[3], final_ls_11[3], final_ls_11} + {final_ext1_11[4], final_ext1_11} + {final_ext2_11[4], final_ext2_11};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[11] = l_tot_11[5];
    wire signed [3:0] final_ls_12 = $signed(ls1_bus[51:48]);
    wire signed [4:0] final_ext1_12 = $signed(ext1b_reg[64:60]);
    wire signed [4:0] final_ext2_12 = $signed(ext_depermuted[64:60]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_12 = {final_ls_12[3], final_ls_12[3], final_ls_12} + {final_ext1_12[4], final_ext1_12} + {final_ext2_12[4], final_ext2_12};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[12] = l_tot_12[5];
    wire signed [3:0] final_ls_13 = $signed(ls1_bus[55:52]);
    wire signed [4:0] final_ext1_13 = $signed(ext1b_reg[69:65]);
    wire signed [4:0] final_ext2_13 = $signed(ext_depermuted[69:65]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_13 = {final_ls_13[3], final_ls_13[3], final_ls_13} + {final_ext1_13[4], final_ext1_13} + {final_ext2_13[4], final_ext2_13};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[13] = l_tot_13[5];
    wire signed [3:0] final_ls_14 = $signed(ls1_bus[59:56]);
    wire signed [4:0] final_ext1_14 = $signed(ext1b_reg[74:70]);
    wire signed [4:0] final_ext2_14 = $signed(ext_depermuted[74:70]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_14 = {final_ls_14[3], final_ls_14[3], final_ls_14} + {final_ext1_14[4], final_ext1_14} + {final_ext2_14[4], final_ext2_14};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[14] = l_tot_14[5];
    wire signed [3:0] final_ls_15 = $signed(ls1_bus[63:60]);
    wire signed [4:0] final_ext1_15 = $signed(ext1b_reg[79:75]);
    wire signed [4:0] final_ext2_15 = $signed(ext_depermuted[79:75]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [5:0] l_tot_15 = {final_ls_15[3], final_ls_15[3], final_ls_15} + {final_ext1_15[4], final_ext1_15} + {final_ext2_15[4], final_ext2_15};
    /* verilator lint_on UNUSEDSIGNAL */
    assign dec_data_comb[15] = l_tot_15[5];
    wire [15:0] reenc_inter;
    assign reenc_inter[7] = dec_data_comb[0];
    assign reenc_inter[9] = dec_data_comb[1];
    assign reenc_inter[5] = dec_data_comb[2];
    assign reenc_inter[6] = dec_data_comb[3];
    assign reenc_inter[14] = dec_data_comb[4];
    assign reenc_inter[10] = dec_data_comb[5];
    assign reenc_inter[12] = dec_data_comb[6];
    assign reenc_inter[8] = dec_data_comb[7];
    assign reenc_inter[1] = dec_data_comb[8];
    assign reenc_inter[2] = dec_data_comb[9];
    assign reenc_inter[13] = dec_data_comb[10];
    assign reenc_inter[15] = dec_data_comb[11];
    assign reenc_inter[4] = dec_data_comb[12];
    assign reenc_inter[11] = dec_data_comb[13];
    assign reenc_inter[0] = dec_data_comb[14];
    assign reenc_inter[3] = dec_data_comb[15];
    wire [15:0] reenc_par1;
    assign reenc_par1[0] = dec_data_comb[0] ^ 1'b0 ^ 1'b0;
    assign reenc_par1[1] = dec_data_comb[1] ^ dec_data_comb[0] ^ 1'b0;
    assign reenc_par1[2] = dec_data_comb[2] ^ dec_data_comb[1] ^ dec_data_comb[0];
    assign reenc_par1[3] = dec_data_comb[3] ^ dec_data_comb[2] ^ dec_data_comb[1];
    assign reenc_par1[4] = dec_data_comb[4] ^ dec_data_comb[3] ^ dec_data_comb[2];
    assign reenc_par1[5] = dec_data_comb[5] ^ dec_data_comb[4] ^ dec_data_comb[3];
    assign reenc_par1[6] = dec_data_comb[6] ^ dec_data_comb[5] ^ dec_data_comb[4];
    assign reenc_par1[7] = dec_data_comb[7] ^ dec_data_comb[6] ^ dec_data_comb[5];
    assign reenc_par1[8] = dec_data_comb[8] ^ dec_data_comb[7] ^ dec_data_comb[6];
    assign reenc_par1[9] = dec_data_comb[9] ^ dec_data_comb[8] ^ dec_data_comb[7];
    assign reenc_par1[10] = dec_data_comb[10] ^ dec_data_comb[9] ^ dec_data_comb[8];
    assign reenc_par1[11] = dec_data_comb[11] ^ dec_data_comb[10] ^ dec_data_comb[9];
    assign reenc_par1[12] = dec_data_comb[12] ^ dec_data_comb[11] ^ dec_data_comb[10];
    assign reenc_par1[13] = dec_data_comb[13] ^ dec_data_comb[12] ^ dec_data_comb[11];
    assign reenc_par1[14] = dec_data_comb[14] ^ dec_data_comb[13] ^ dec_data_comb[12];
    assign reenc_par1[15] = dec_data_comb[15] ^ dec_data_comb[14] ^ dec_data_comb[13];
    wire [15:0] reenc_par2;
    assign reenc_par2[0] = reenc_inter[0] ^ 1'b0 ^ 1'b0;
    assign reenc_par2[1] = reenc_inter[1] ^ reenc_inter[0] ^ 1'b0;
    assign reenc_par2[2] = reenc_inter[2] ^ reenc_inter[1] ^ reenc_inter[0];
    assign reenc_par2[3] = reenc_inter[3] ^ reenc_inter[2] ^ reenc_inter[1];
    assign reenc_par2[4] = reenc_inter[4] ^ reenc_inter[3] ^ reenc_inter[2];
    assign reenc_par2[5] = reenc_inter[5] ^ reenc_inter[4] ^ reenc_inter[3];
    assign reenc_par2[6] = reenc_inter[6] ^ reenc_inter[5] ^ reenc_inter[4];
    assign reenc_par2[7] = reenc_inter[7] ^ reenc_inter[6] ^ reenc_inter[5];
    assign reenc_par2[8] = reenc_inter[8] ^ reenc_inter[7] ^ reenc_inter[6];
    assign reenc_par2[9] = reenc_inter[9] ^ reenc_inter[8] ^ reenc_inter[7];
    assign reenc_par2[10] = reenc_inter[10] ^ reenc_inter[9] ^ reenc_inter[8];
    assign reenc_par2[11] = reenc_inter[11] ^ reenc_inter[10] ^ reenc_inter[9];
    assign reenc_par2[12] = reenc_inter[12] ^ reenc_inter[11] ^ reenc_inter[10];
    assign reenc_par2[13] = reenc_inter[13] ^ reenc_inter[12] ^ reenc_inter[11];
    assign reenc_par2[14] = reenc_inter[14] ^ reenc_inter[13] ^ reenc_inter[12];
    assign reenc_par2[15] = reenc_inter[15] ^ reenc_inter[14] ^ reenc_inter[13];
    wire [47:0] reencoded_cw = {reenc_par2, reenc_par1, dec_data_comb};
    wire [47:0] err_diff = reencoded_cw ^ cw_reg;
    function automatic [5:0] calc_popcount;
        input [47:0] v;
        integer idx;
        reg [5:0] acc;
        begin
            acc = 6'd0;
            for (idx = 0; idx < 48; idx = idx + 1) begin
                acc = acc + {{5{1'b0}}, v[idx]};
            end
            calc_popcount = acc;
        end
    endfunction
    wire [5:0] err_weight = calc_popcount(err_diff);
    wire err_det_comb  = (err_diff != 0);
    wire err_corr_comb = err_det_comb && (err_weight <= 6'd2);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= S_IDLE;
            cw_reg          <= 48'b0;
            la_reg          <= 80'b0;
            ext1b_reg       <= 80'b0;
            codeword_out    <= 48'b0;
            data_out        <= 16'b0;
            error_detected  <= 1'b0;
            error_corrected <= 1'b0;
            valid_out       <= 1'b0;
        end else begin
            valid_out <= 1'b0;
            case (state)
                S_IDLE: begin
                    if (encode_en) begin
                        codeword_out    <= encoded_cw;
                        data_out        <= 16'b0;
                        error_detected  <= 1'b0;
                        error_corrected <= 1'b0;
                        valid_out       <= 1'b1;
                    end else if (decode_en) begin
                        cw_reg <= codeword_in;
                        la_reg <= 80'b0;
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
                    codeword_out    <= 48'b0;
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
