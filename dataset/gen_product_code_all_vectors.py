#!/usr/bin/env python3
"""Generate all 2D SECDED x SECDED Product Code exhaustive (w4/w8) and CRV (w16..w128) JSONL datasets."""

from generate_vectors import ECCDatasetGenerator

WIDTHS = (
    (4, "exhaust"),
    (8, "exhaust"),
    (16, "crv"),
    (32, "crv"),
    (64, "crv"),
    (128, "crv"),
)

if __name__ == "__main__":
    for w, kind in WIDTHS:
        g = ECCDatasetGenerator(f"core_cc_vectors_product_code_w{w}_{kind}.jsonl")
        g.generate_product_code_vectors(w)
        g.save_to_file()
