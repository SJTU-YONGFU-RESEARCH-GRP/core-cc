#include <algorithm>
#include <cctype>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <set>
#include <string>

// Select DUT at compile time (-DTEST_PARITY, -DTEST_REPETITION, etc.)
#if defined(TEST_HAMMING_SEC)
    #include "Vhamming_sec_ecc.h"
    #define DUT_CLASS Vhamming_sec_ecc
    #define TARGET_MODULE "hamming_sec_ecc"
#elif defined(TEST_SECDED)
    #include "Vextended_hamming_secded_ecc.h"
    #define DUT_CLASS Vextended_hamming_secded_ecc
    #define TARGET_MODULE "extended_hamming_secded_ecc"
#elif defined(TEST_REPETITION)
    #include "Vrepetition_ecc.h"
    #define DUT_CLASS Vrepetition_ecc
    #define TARGET_MODULE "repetition_ecc"
#elif defined(TEST_CRC)
    #if defined(CRC_USE_COMB)
        #if DATA_WIDTH == 4
            #include "Vcrc_ecc_w4.h"
            #define DUT_CLASS Vcrc_ecc_w4
        #elif DATA_WIDTH == 8
            #include "Vcrc_ecc_w8.h"
            #define DUT_CLASS Vcrc_ecc_w8
        #elif DATA_WIDTH == 16
            #include "Vcrc_ecc_w16.h"
            #define DUT_CLASS Vcrc_ecc_w16
        #elif DATA_WIDTH == 32
            #include "Vcrc_ecc_w32.h"
            #define DUT_CLASS Vcrc_ecc_w32
        #elif DATA_WIDTH == 64
            #include "Vcrc_ecc_w64.h"
            #define DUT_CLASS Vcrc_ecc_w64
        #elif DATA_WIDTH == 128
            #include "Vcrc_ecc_w128.h"
            #define DUT_CLASS Vcrc_ecc_w128
        #else
            #error "CRC_USE_COMB requires DATA_WIDTH in {4,8,16,32,64,128}"
        #endif
    #else
        #include "Vcrc_ecc.h"
        #define DUT_CLASS Vcrc_ecc
    #endif
    #define TARGET_MODULE "crc_ecc"
#elif defined(TEST_BCH)
    #if defined(BCH_USE_WRAPPER)
        #include "Vbch_ecc.h"
        #define DUT_CLASS Vbch_ecc
    #elif DATA_WIDTH == 4
        #include "Vbch_ecc_w4.h"
        #define DUT_CLASS Vbch_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vbch_ecc_w8.h"
        #define DUT_CLASS Vbch_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vbch_ecc_w16.h"
        #define DUT_CLASS Vbch_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vbch_ecc_w32.h"
        #define DUT_CLASS Vbch_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vbch_ecc_w64.h"
        #define DUT_CLASS Vbch_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vbch_ecc_w128.h"
        #define DUT_CLASS Vbch_ecc_w128
    #else
        #include "Vbch_ecc.h"
        #define DUT_CLASS Vbch_ecc
    #endif
    #define TARGET_MODULE "bch_ecc"
#elif defined(TEST_RS)
    #if DATA_WIDTH == 4
        #include "Vreed_solomon_ecc_w4.h"
        #define DUT_CLASS Vreed_solomon_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vreed_solomon_ecc_w8.h"
        #define DUT_CLASS Vreed_solomon_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vreed_solomon_ecc_w16.h"
        #define DUT_CLASS Vreed_solomon_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vreed_solomon_ecc_w32.h"
        #define DUT_CLASS Vreed_solomon_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vreed_solomon_ecc_w64.h"
        #define DUT_CLASS Vreed_solomon_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vreed_solomon_ecc_w128.h"
        #define DUT_CLASS Vreed_solomon_ecc_w128
    #else
        #include "Vreed_solomon_ecc_w32.h"
        #define DUT_CLASS Vreed_solomon_ecc_w32
    #endif
    #define TARGET_MODULE "reed_solomon_ecc"
#elif defined(TEST_GOLAY)
    #if defined(GOLAY_USE_WRAPPER)
        #include "Vgolay_ecc.h"
        #define DUT_CLASS Vgolay_ecc
    #elif DATA_WIDTH == 4
        #include "Vgolay_ecc_w4.h"
        #define DUT_CLASS Vgolay_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vgolay_ecc_w8.h"
        #define DUT_CLASS Vgolay_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vgolay_ecc_w16.h"
        #define DUT_CLASS Vgolay_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vgolay_ecc_w32.h"
        #define DUT_CLASS Vgolay_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vgolay_ecc_w64.h"
        #define DUT_CLASS Vgolay_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vgolay_ecc_w128.h"
        #define DUT_CLASS Vgolay_ecc_w128
    #else
        #error "TEST_GOLAY requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "golay_ecc"
#elif defined(TEST_POLAR)
    #if defined(POLAR_USE_WRAPPER)
        #include "Vpolar_ecc.h"
        #define DUT_CLASS Vpolar_ecc
    #elif DATA_WIDTH == 4
        #include "Vpolar_ecc_w4.h"
        #define DUT_CLASS Vpolar_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vpolar_ecc_w8.h"
        #define DUT_CLASS Vpolar_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vpolar_ecc_w16.h"
        #define DUT_CLASS Vpolar_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vpolar_ecc_w32.h"
        #define DUT_CLASS Vpolar_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vpolar_ecc_w64.h"
        #define DUT_CLASS Vpolar_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vpolar_ecc_w128.h"
        #define DUT_CLASS Vpolar_ecc_w128
    #else
        #error "TEST_POLAR requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "polar_ecc"
#elif defined(TEST_TURBO)
    #if defined(TURBO_USE_WRAPPER)
        #include "Vturbo_ecc.h"
        #define DUT_CLASS Vturbo_ecc
    #elif DATA_WIDTH == 4
        #include "Vturbo_ecc_w4.h"
        #define DUT_CLASS Vturbo_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vturbo_ecc_w8.h"
        #define DUT_CLASS Vturbo_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vturbo_ecc_w16.h"
        #define DUT_CLASS Vturbo_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vturbo_ecc_w32.h"
        #define DUT_CLASS Vturbo_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vturbo_ecc_w64.h"
        #define DUT_CLASS Vturbo_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vturbo_ecc_w128.h"
        #define DUT_CLASS Vturbo_ecc_w128
    #else
        #error "TEST_TURBO requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "turbo_ecc"
#elif defined(TEST_LDPC)
    #if defined(LDPC_USE_WRAPPER)
        #include "Vldpc_ecc.h"
        #define DUT_CLASS Vldpc_ecc
    #elif DATA_WIDTH == 4
        #include "Vldpc_ecc_w4.h"
        #define DUT_CLASS Vldpc_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vldpc_ecc_w8.h"
        #define DUT_CLASS Vldpc_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vldpc_ecc_w16.h"
        #define DUT_CLASS Vldpc_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vldpc_ecc_w32.h"
        #define DUT_CLASS Vldpc_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vldpc_ecc_w64.h"
        #define DUT_CLASS Vldpc_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vldpc_ecc_w128.h"
        #define DUT_CLASS Vldpc_ecc_w128
    #else
        #error "TEST_LDPC requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "ldpc_ecc"
#elif defined(TEST_RM)
    #if defined(RM_USE_WRAPPER)
        #include "Vreed_muller_ecc.h"
        #define DUT_CLASS Vreed_muller_ecc
    #elif DATA_WIDTH == 4
        #include "Vreed_muller_ecc_w4.h"
        #define DUT_CLASS Vreed_muller_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vreed_muller_ecc_w8.h"
        #define DUT_CLASS Vreed_muller_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vreed_muller_ecc_w16.h"
        #define DUT_CLASS Vreed_muller_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vreed_muller_ecc_w32.h"
        #define DUT_CLASS Vreed_muller_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vreed_muller_ecc_w64.h"
        #define DUT_CLASS Vreed_muller_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vreed_muller_ecc_w128.h"
        #define DUT_CLASS Vreed_muller_ecc_w128
    #else
        #error "TEST_RM requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "reed_muller_ecc"
#elif defined(TEST_FIRE_CODE)
    #if defined(FIRE_USE_WRAPPER)
        #include "Vfire_code_ecc.h"
        #define DUT_CLASS Vfire_code_ecc
    #elif DATA_WIDTH == 4
        #include "Vfire_code_ecc_w4.h"
        #define DUT_CLASS Vfire_code_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vfire_code_ecc_w8.h"
        #define DUT_CLASS Vfire_code_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vfire_code_ecc_w16.h"
        #define DUT_CLASS Vfire_code_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vfire_code_ecc_w32.h"
        #define DUT_CLASS Vfire_code_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vfire_code_ecc_w64.h"
        #define DUT_CLASS Vfire_code_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vfire_code_ecc_w128.h"
        #define DUT_CLASS Vfire_code_ecc_w128
    #else
        #error "TEST_FIRE_CODE requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "fire_code_ecc"
#elif defined(TEST_CYCLIC)
    #if defined(CYCLIC_USE_WRAPPER)
        #include "Vcyclic_ecc.h"
        #define DUT_CLASS Vcyclic_ecc
    #elif DATA_WIDTH == 4
        #include "Vcyclic_ecc_w4.h"
        #define DUT_CLASS Vcyclic_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vcyclic_ecc_w8.h"
        #define DUT_CLASS Vcyclic_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vcyclic_ecc_w16.h"
        #define DUT_CLASS Vcyclic_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vcyclic_ecc_w32.h"
        #define DUT_CLASS Vcyclic_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vcyclic_ecc_w64.h"
        #define DUT_CLASS Vcyclic_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vcyclic_ecc_w128.h"
        #define DUT_CLASS Vcyclic_ecc_w128
    #else
        #error "TEST_CYCLIC requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "cyclic_ecc"
#elif defined(TEST_CONVOLUTIONAL)
    #if defined(CONVOLUTIONAL_USE_WRAPPER)
        #include "Vconvolutional_ecc.h"
        #define DUT_CLASS Vconvolutional_ecc
    #elif DATA_WIDTH == 4
        #include "Vconvolutional_ecc_w4.h"
        #define DUT_CLASS Vconvolutional_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vconvolutional_ecc_w8.h"
        #define DUT_CLASS Vconvolutional_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vconvolutional_ecc_w16.h"
        #define DUT_CLASS Vconvolutional_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vconvolutional_ecc_w32.h"
        #define DUT_CLASS Vconvolutional_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vconvolutional_ecc_w64.h"
        #define DUT_CLASS Vconvolutional_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vconvolutional_ecc_w128.h"
        #define DUT_CLASS Vconvolutional_ecc_w128
    #else
        #error "TEST_CONVOLUTIONAL requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "convolutional_ecc"
#elif defined(TEST_PRODUCT_CODE)
    #if defined(PRODUCT_CODE_USE_WRAPPER)
        #include "Vproduct_code_ecc.h"
        #define DUT_CLASS Vproduct_code_ecc
    #elif DATA_WIDTH == 4
        #include "Vproduct_code_ecc_w4.h"
        #define DUT_CLASS Vproduct_code_ecc_w4
    #elif DATA_WIDTH == 8
        #include "Vproduct_code_ecc_w8.h"
        #define DUT_CLASS Vproduct_code_ecc_w8
    #elif DATA_WIDTH == 16
        #include "Vproduct_code_ecc_w16.h"
        #define DUT_CLASS Vproduct_code_ecc_w16
    #elif DATA_WIDTH == 32
        #include "Vproduct_code_ecc_w32.h"
        #define DUT_CLASS Vproduct_code_ecc_w32
    #elif DATA_WIDTH == 64
        #include "Vproduct_code_ecc_w64.h"
        #define DUT_CLASS Vproduct_code_ecc_w64
    #elif DATA_WIDTH == 128
        #include "Vproduct_code_ecc_w128.h"
        #define DUT_CLASS Vproduct_code_ecc_w128
    #else
        #error "TEST_PRODUCT_CODE requires DATA_WIDTH in {4,8,16,32,64,128}"
    #endif
    #define TARGET_MODULE "product_code_ecc"
#else
    #include "Vparity_ecc.h"
    #define DUT_CLASS Vparity_ecc
    #define TARGET_MODULE "parity_ecc"
#endif

#include "verilated.h"
#include "ecc_test_utils.h"

#ifndef DATA_WIDTH
#define DATA_WIDTH 8
#endif

#ifndef REPETITION_FACTOR
#define REPETITION_FACTOR 3
#endif

#if defined(TEST_REPETITION)
    #define CODEWORD_USES_WIDE (DATA_WIDTH * REPETITION_FACTOR > 64)
#elif defined(TEST_PARITY)
    #define CODEWORD_USES_WIDE (DATA_WIDTH + 1 > 64)
#elif defined(TEST_CRC)
    #define CODEWORD_USES_WIDE (DATA_WIDTH + 8 > 64)
#elif defined(TEST_BCH)
    #if defined(BCH_USE_WRAPPER)
        #define CODEWORD_USES_WIDE 1
    #else
        #define CODEWORD_USES_WIDE (DATA_WIDTH > 32)
    #endif
#elif defined(TEST_RS)
    #define CODEWORD_USES_WIDE (DATA_WIDTH > 32)
#elif defined(TEST_GOLAY)
    #define CODEWORD_USES_WIDE ((((DATA_WIDTH + 7) / 8) * 23) > 64)
#elif defined(TEST_POLAR)
    #define CODEWORD_USES_WIDE (DATA_WIDTH > 32)
#elif defined(TEST_TURBO)
    #define CODEWORD_USES_WIDE ((3 * DATA_WIDTH) > 64)
#elif defined(TEST_LDPC) || defined(TEST_RM) || defined(TEST_FIRE_CODE) || defined(TEST_CYCLIC)
    #define CODEWORD_USES_WIDE (DATA_WIDTH > 32)
#elif defined(TEST_CONVOLUTIONAL)
    #define CODEWORD_USES_WIDE (((DATA_WIDTH + 2) * 2) > 64)
#elif defined(TEST_PRODUCT_CODE)
    #define CODEWORD_USES_WIDE (DATA_WIDTH > 16)
#else
    #define CALC_SEC_WIDTH(dw) \
        ((dw) <= 2 ? 5 : (dw) <= 4 ? 7 : (dw) <= 8 ? 12 : (dw) <= 16 ? 21 : \
         (dw) <= 32 ? 38 : (dw) <= 64 ? 71 : 136)
    #if defined(TEST_SECDED)
        #define CODEWORD_USES_WIDE (CALC_SEC_WIDTH(DATA_WIDTH) + 1 > 64)
    #else
        #define CODEWORD_USES_WIDE (CALC_SEC_WIDTH(DATA_WIDTH) > 64)
    #endif
#endif

// Minimal JSON field extractor for our flat JSONL lines
static std::string get_json_val(const std::string& json, const std::string& key, bool is_string) {
    const std::string search = "\"" + key + "\":";
    size_t pos = json.find(search);
    if (pos == std::string::npos) return "";
    pos += search.length();
    while (pos < json.size() && json[pos] == ' ') pos++;

    if (is_string) {
        if (pos < json.size() && json[pos] == '"') pos++;
        size_t end = json.find('"', pos);
        if (end == std::string::npos) return "";
        return json.substr(pos, end - pos);
    }

    size_t end = json.find_first_of(",}", pos);
    if (end == std::string::npos) end = json.size();
    std::string val = json.substr(pos, end - pos);
    while (!val.empty() && val.back() == ' ') val.pop_back();
    return val;
}

static BitArray hex_to_bitarray(const std::string& hex_str) {
    BitArray ba;
    if (hex_str.size() < 3 || hex_str[0] != '0' ||
        (hex_str[1] != 'x' && hex_str[1] != 'X')) {
        return ba;
    }

    const std::string clean = hex_str.substr(2);
    const int len = static_cast<int>(clean.length());
    for (int i = 0; i < len; i++) {
        char c = clean[len - 1 - i];
        uint8_t nibble = 0;
        if (c >= '0' && c <= '9') nibble = static_cast<uint8_t>(c - '0');
        else if (c >= 'a' && c <= 'f') nibble = static_cast<uint8_t>(c - 'a' + 10);
        else if (c >= 'A' && c <= 'F') nibble = static_cast<uint8_t>(c - 'A' + 10);
        for (int b = 0; b < 4; b++) {
            ba.set_bit(i * 4 + b, (nibble >> b) & 1);
        }
    }
    return ba;
}

static void set_codeword_in(DUT_CLASS* dut, const BitArray& cw, int cw_width) {
#if CODEWORD_USES_WIDE
    SET_WIDE_PORT(dut, codeword_in, cw, cw_width);
#else
    (void)cw_width;
    dut->codeword_in = to_u64(cw);
#endif
}

static BitArray get_codeword_out(DUT_CLASS* dut, int cw_width) {
    BitArray ba;
#if CODEWORD_USES_WIDE
    #if defined(TEST_BCH) && defined(BCH_USE_WRAPPER)
        (void)cw_width;
        GET_WIDE_PORT(dut, codeword_out, ba, 255);
    #else
        GET_WIDE_PORT(dut, codeword_out, ba, cw_width);
    #endif
#else
    (void)cw_width;
    ba = from_u64(dut->codeword_out);
#endif
    return ba;
}

#if DATA_WIDTH > 64
    #define SET_DATA_IN_PORT(dut, val) SET_WIDE_PORT(dut, data_in, val, DATA_WIDTH)
    #define GET_DATA_OUT_PORT(dut, val) GET_WIDE_PORT(dut, data_out, val, DATA_WIDTH)
#else
    #define SET_DATA_IN_PORT(dut, val) (dut)->data_in = to_u64(val)
    #define GET_DATA_OUT_PORT(dut, val) (val) = from_u64((dut)->data_out)
#endif

static int get_error_corrected(DUT_CLASS* dut) {
#if defined(TEST_PARITY)
    (void)dut;
    return 0;
#else
    return dut->error_corrected;
#endif
}

struct BitArrayLess {
    bool operator()(const BitArray& a, const BitArray& b) const {
        for (int i = MAX_WORDS - 1; i >= 0; i--) {
            if (a.words[i] != b.words[i]) {
                return a.words[i] < b.words[i];
            }
        }
        return false;
    }
};

static std::string format_bitarray_hex(const BitArray& ba, int bit_width) {
    int top_word = (bit_width - 1) / 32;
    while (top_word > 0 && ba.words[top_word] == 0) {
        top_word--;
    }
    std::string out = "0x";
    const char* hex = "0123456789abcdef";
    for (int w = top_word; w >= 0; w--) {
        uint32_t v = ba.words[w];
        bool started = (w != top_word);
        for (int shift = 28; shift >= 0; shift -= 4) {
            uint8_t nib = static_cast<uint8_t>((v >> shift) & 0xfU);
            if (started || nib != 0 || (w == 0 && shift == 0)) {
                out.push_back(hex[nib]);
                started = true;
            }
        }
    }
    return out;
}

static bool contains_ci(const std::string& haystack, const std::string& needle) {
    auto it = std::search(
        haystack.begin(), haystack.end(),
        needle.begin(), needle.end(),
        [](char a, char b) {
            return std::tolower(static_cast<unsigned char>(a)) ==
                   std::tolower(static_cast<unsigned char>(b));
        });
    return it != haystack.end();
}

static bool is_poison_or_isolation(const std::string& test_desc) {
    return contains_ci(test_desc, "poison") ||
           contains_ci(test_desc, "isolation") ||
           contains_ci(test_desc, "Case 2");
}

static bool is_clean_oracle_vector(
    const std::string& test_desc,
    const BitArray& data_in,
    const BitArray& exp_data_out,
    int exp_detect,
    int exp_correct) {
    return (exp_detect == 0) && (exp_correct == 0) &&
           (data_in == exp_data_out) &&
           !is_poison_or_isolation(test_desc) &&
           !contains_ci(test_desc, "Overall-Parity Flip");
}

#if defined(TEST_BCH) && (DATA_WIDTH == 128)
    #define DECODE_MAX_CYCLES 2500
#elif defined(TEST_BCH) && (DATA_WIDTH == 64)
    #define DECODE_MAX_CYCLES 512
#elif defined(TEST_BCH) && (DATA_WIDTH == 32)
    #define DECODE_MAX_CYCLES 256
#elif defined(TEST_BCH) && (DATA_WIDTH == 16) && defined(BCH_FSM_DECODER)
    // BCH(31,16,t=3): BM ~2t + Chien n=31 + syndrome/handshake
    #define DECODE_MAX_CYCLES 256
#elif defined(TEST_LDPC) || defined(TEST_FIRE_CODE) || defined(TEST_CYCLIC) || \
      defined(TEST_CONVOLUTIONAL)
    #define DECODE_MAX_CYCLES 256
#else
    #define DECODE_MAX_CYCLES 100
#endif

static void tick_cycle(DUT_CLASS* dut) {
    dut->clk = 0;
    dut->eval();
    dut->clk = 1;
    dut->eval();
}

static void reset_dut(DUT_CLASS* dut) {
    dut->encode_en = 0;
    dut->decode_en = 0;
    dut->rst_n = 0;
    dut->eval();
    dut->rst_n = 1;
    dut->eval();
}

// Wait up to max_cycles for valid_out while asserting *en_port (pulsed or held).
static bool wait_for_valid(
    DUT_CLASS* dut,
    CData& en_port,
    bool pulse_once,
    int max_cycles,
    int* cycles_out) {
    en_port = 1;
    if (pulse_once) {
        tick_cycle(dut);
        en_port = 0;
        if (dut->valid_out) {
            if (cycles_out) *cycles_out = 1;
            return true;
        }
    }
    const int start_cycle = pulse_once ? 2 : 1;
    for (int c = start_cycle; c <= max_cycles; c++) {
        tick_cycle(dut);
        if (dut->valid_out) {
            en_port = 0;
            if (cycles_out) *cycles_out = c;
            return true;
        }
    }
    en_port = 0;
    if (cycles_out) *cycles_out = max_cycles;
    return false;
}

static bool encode_until_valid(DUT_CLASS* dut, int* cycles_out) {
    return wait_for_valid(dut, dut->encode_en, true, DECODE_MAX_CYCLES, cycles_out);
}

static bool decode_until_valid(DUT_CLASS* dut, int* cycles_out) {
#if defined(TEST_TURBO) || defined(TEST_LDPC) || defined(TEST_FIRE_CODE) || \
    defined(TEST_CYCLIC) || defined(TEST_CONVOLUTIONAL) || defined(TEST_PRODUCT_CODE) || \
    (defined(TEST_BCH) && \
    (DATA_WIDTH == 32 || DATA_WIDTH == 64 || DATA_WIDTH == 128 || \
     (DATA_WIDTH == 16 && defined(BCH_FSM_DECODER))))
    // FSM decoder: pulse decode_en once, then poll valid_out.
    return wait_for_valid(dut, dut->decode_en, true, DECODE_MAX_CYCLES, cycles_out);
#else
    // Combinational / single-cycle decode: hold decode_en while waiting for valid_out.
    return wait_for_valid(dut, dut->decode_en, false, DECODE_MAX_CYCLES, cycles_out);
#endif
}

static bool run_encode_step(
    DUT_CLASS* dut,
    const BitArray& data_in,
    int cw_width,
    const std::string& test_desc,
    const char* stage,
    BitArray* encoded_out,
    int* timeout_count) {
    const BitArray zero_cw;
    reset_dut(dut);
    SET_DATA_IN_PORT(dut, data_in);
    set_codeword_in(dut, zero_cw, cw_width);

    int cycles = 0;
    if (!encode_until_valid(dut, &cycles)) {
        (*timeout_count)++;
        std::cout << "FAIL (" << stage << " timeout): " << test_desc << std::endl;
        std::cout << "  valid_out not asserted within " << DECODE_MAX_CYCLES
                  << " cycles" << std::endl;
        return false;
    }

    *encoded_out = get_codeword_out(dut, cw_width);
    const int enc_det = dut->error_detected;
    const int enc_cor = get_error_corrected(dut);
    if (enc_det != 0 || enc_cor != 0) {
        std::cout << "FAIL (" << stage << " flags): " << test_desc << std::endl;
        std::cout << "  expected det=0 cor=0 during encode, got det="
                  << enc_det << " cor=" << enc_cor << std::endl;
        return false;
    }
    return true;
}

static bool run_encode_oracle_check(
    DUT_CLASS* dut,
    const BitArray& data_in,
    const BitArray& expected_cw,
    int cw_width,
    const std::string& expected_cw_str,
    const std::string& test_desc,
    int* timeout_count) {
    BitArray actual_cw;
    if (!run_encode_step(dut, data_in, cw_width, test_desc, "encode", &actual_cw, timeout_count)) {
        return false;
    }
    if (actual_cw != expected_cw) {
        std::cout << "FAIL (encode mismatch): " << test_desc << std::endl;
        std::cout << "  expected codeword_out=" << expected_cw_str << std::endl;
        std::cout << "  actual   codeword_out=" << format_bitarray_hex(actual_cw, cw_width)
                  << std::endl;
        return false;
    }
    return true;
}

static bool run_encode_roundtrip_check(
    DUT_CLASS* dut,
    const BitArray& data_in,
    int cw_width,
    const std::string& data_in_str,
    const std::string& test_desc,
    int* timeout_count) {
    BitArray encoded_cw;
    if (!run_encode_step(
            dut, data_in, cw_width, test_desc, "round-trip encode",
            &encoded_cw, timeout_count)) {
        return false;
    }

    const BitArray zero_data;
    reset_dut(dut);
    SET_DATA_IN_PORT(dut, zero_data);
    set_codeword_in(dut, encoded_cw, cw_width);

    int cycles = 0;
    if (!decode_until_valid(dut, &cycles)) {
        (*timeout_count)++;
        std::cout << "FAIL (round-trip decode timeout): " << test_desc << std::endl;
        std::cout << "  valid_out not asserted within " << DECODE_MAX_CYCLES
                  << " cycles" << std::endl;
        return false;
    }

    BitArray decoded_data;
    GET_DATA_OUT_PORT(dut, decoded_data);
    const int det = dut->error_detected;
    const int cor = get_error_corrected(dut);
    if (decoded_data != data_in || det != 0 || cor != 0) {
        std::cout << "FAIL (round-trip mismatch): " << test_desc << std::endl;
        std::cout << "  expected data_out=" << data_in_str << " det=0 cor=0" << std::endl;
        std::cout << "  actual   data_out=" << format_bitarray_hex(decoded_data, DATA_WIDTH)
                  << " det=" << det << " cor=" << cor
                  << " codeword=" << format_bitarray_hex(encoded_cw, cw_width) << std::endl;
        return false;
    }
    return true;
}

static bool run_decode_check(
    DUT_CLASS* dut,
    const BitArray& data_in,
    const BitArray& codeword_in,
    const BitArray& exp_data_out,
    int cw_width,
    int exp_detect,
    int exp_correct,
    const std::string& exp_data_str,
    const std::string& test_desc,
    int* timeout_count) {
    reset_dut(dut);
    SET_DATA_IN_PORT(dut, data_in);
    set_codeword_in(dut, codeword_in, cw_width);

    int decode_cycles = 0;
    if (!decode_until_valid(dut, &decode_cycles)) {
        (*timeout_count)++;
        std::cout << "FAIL (timeout): " << test_desc << std::endl;
        std::cout << "  valid_out not asserted within " << DECODE_MAX_CYCLES
                  << " cycles" << std::endl;
        return false;
    }

    BitArray actual_data_out;
    GET_DATA_OUT_PORT(dut, actual_data_out);
    const int actual_detect = dut->error_detected;
    const int actual_correct = get_error_corrected(dut);

    if (actual_data_out == exp_data_out &&
        actual_detect == exp_detect &&
        actual_correct == exp_correct) {
        return true;
    }

    std::cout << "FAIL: " << test_desc << std::endl;
    std::cout << "  expected data_out=" << exp_data_str
              << " det=" << exp_detect << " cor=" << exp_correct << std::endl;
    std::cout << "  actual   data_out=" << format_bitarray_hex(actual_data_out, DATA_WIDTH)
              << " det=" << actual_detect << " cor=" << actual_correct << std::endl;
    return false;
}

static bool vector_matches_filter(
    const std::string& module_name,
    int vector_dw,
    const std::string& line) {
    if (module_name != TARGET_MODULE || vector_dw != DATA_WIDTH) {
        return false;
    }

#if defined(TEST_REPETITION)
    std::string rep_str = get_json_val(line, "repetition_factor", false);
    if (!rep_str.empty()) {
        int vector_rep = std::stoi(rep_str);
        if (vector_rep != REPETITION_FACTOR) return false;
    }
#endif

    return true;
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);

    const char* dataset_env = std::getenv("CORE_CC_DATASET");
    std::string dataset_path = dataset_env ? dataset_env : "../dataset/core_cc_vectors.jsonl";

    std::ifstream infile(dataset_path);
    if (!infile.is_open()) {
        dataset_path = "dataset/core_cc_vectors.jsonl";
        infile.open(dataset_path);
    }
    if (!infile.is_open()) {
        std::cerr << "ERROR: cannot open dataset: " << dataset_path << std::endl;
        return 1;
    }

    DUT_CLASS* dut = new DUT_CLASS();

    std::cout << "\n==================================================" << std::endl;
    std::cout << " CORE-CC Universal Driver" << std::endl;
    std::cout << " Target: " << TARGET_MODULE << " (DATA_WIDTH=" << DATA_WIDTH;
#if defined(TEST_REPETITION)
    std::cout << ", REPETITION_FACTOR=" << REPETITION_FACTOR;
#endif
    std::cout << ")" << std::endl;
    std::cout << " Dataset: " << dataset_path << std::endl;
    std::cout << "==================================================" << std::endl;

    std::string line;
    int pass_count = 0;
    int fail_count = 0;
    int skipped_count = 0;
    int timeout_count = 0;
    int encode_oracle_ok = 0;
    int encode_rt_ok = 0;
    int encode_fail_count = 0;
    std::set<BitArray, BitArrayLess> seen_encode_inputs;

    while (std::getline(infile, line)) {
        if (line.empty()) continue;

        const std::string module_name = get_json_val(line, "module", true);
        const int vector_dw = std::stoi(get_json_val(line, "data_width", false));
        const int vector_cw = std::stoi(get_json_val(line, "codeword_width", false));

        if (!vector_matches_filter(module_name, vector_dw, line)) {
            skipped_count++;
            continue;
        }

        const std::string test_desc = get_json_val(line, "test_case", true);
        const std::string data_in_str = get_json_val(line, "data_in", true);
        const std::string codeword_in_str = get_json_val(line, "codeword_in", true);
        const std::string exp_data_str = get_json_val(line, "exp_data_out", true);
        const BitArray data_in = hex_to_bitarray(data_in_str);
        const BitArray codeword_in = hex_to_bitarray(codeword_in_str);
        const BitArray exp_data_out = hex_to_bitarray(exp_data_str);
        const int exp_detect = std::stoi(get_json_val(line, "exp_error_detected", false));
        const int exp_correct = std::stoi(get_json_val(line, "exp_error_corrected", false));

        bool vector_ok = true;
        if (is_clean_oracle_vector(test_desc, data_in, exp_data_out, exp_detect, exp_correct)) {
            seen_encode_inputs.insert(data_in);
            if (run_encode_oracle_check(
                    dut, data_in, codeword_in, vector_cw, codeword_in_str,
                    test_desc, &timeout_count)) {
                encode_oracle_ok++;
            } else {
                encode_fail_count++;
                vector_ok = false;
            }
        } else if (!is_poison_or_isolation(test_desc) &&
                   seen_encode_inputs.find(data_in) == seen_encode_inputs.end()) {
            seen_encode_inputs.insert(data_in);
            if (run_encode_roundtrip_check(
                    dut, data_in, vector_cw, data_in_str, test_desc, &timeout_count)) {
                encode_rt_ok++;
            } else {
                encode_fail_count++;
                vector_ok = false;
            }
        }

        if (!run_decode_check(
                dut, data_in, codeword_in, exp_data_out, vector_cw,
                exp_detect, exp_correct, exp_data_str, test_desc, &timeout_count)) {
            vector_ok = false;
        }

        if (vector_ok) {
            pass_count++;
        } else {
            fail_count++;
        }
    }

    std::cout << "--------------------------------------------------" << std::endl;
    std::cout << " Results: " << pass_count << " PASS, " << fail_count << " FAIL, "
              << skipped_count << " skipped";
    if (timeout_count > 0) {
        std::cout << ", " << timeout_count << " timeouts";
    }
    std::cout << std::endl;
    std::cout << " Encode checks: " << encode_oracle_ok << " oracle-matched, "
              << encode_rt_ok << " round-trip, "
              << encode_fail_count << " errors" << std::endl;

    if (fail_count == 0 && pass_count > 0) {
        std::cout << " RESULT: PASS" << std::endl;
    } else {
        std::cout << " RESULT: FAIL" << std::endl;
    }
    std::cout << "==================================================\n" << std::endl;

    delete dut;
    return (fail_count == 0 && pass_count > 0) ? 0 : 1;
}
