#!/usr/bin/env python3
"""
Script kiểm tra tự động bộ dữ liệu mẫu học bổng (Sprint 1 - Team Data hocgi.vn).
- Chỉ sử dụng thư viện chuẩn của Python 3.9+ (không cần cài thêm package ngoài).
- Kiểm tra cấu trúc, trường bắt buộc, giá trị enum, logic số tiền, định dạng ngày & URL, trùng lặp slug.
- Xuất thống kê độ phủ ma trận (Khu vực x Khối ngành x Trường ĐH) cho buổi họp Sprint 1.
- Tự động đồng bộ ra file CSV (UTF-8 BOM) để mở bằng Excel hoặc upload Google Sheets.
"""

from __future__ import annotations

import csv
import json
import re
import sys
from collections import Counter
from datetime import date
from pathlib import Path
from urllib.parse import urlparse


def configure_console_utf8() -> None:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    if hasattr(sys.stderr, "reconfigure"):
        sys.stderr.reconfigure(encoding="utf-8")


ROOT_DIR = Path(__file__).resolve().parent.parent
SCHEMA_PATH = ROOT_DIR / "schemas" / "scholarship_schema_v1.json"
SAMPLE_JSON_PATH = ROOT_DIR / "data" / "samples" / "scholarships_sample_v1.json"
SAMPLE_CSV_PATH = ROOT_DIR / "data" / "samples" / "scholarships_sample_v1.csv"

SLUG_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")


def is_iso_date(val: str) -> bool:
    try:
        date.fromisoformat(val)
        return True
    except ValueError:
        return False


def is_valid_https_url(val: str) -> bool:
    parsed = urlparse(val)
    return parsed.scheme in ("https", "http") and bool(parsed.netloc)


def validate_record(
    idx: int,
    rec: dict,
    schema: dict,
    seen_slugs: set[str],
) -> list[str]:
    errors: list[str] = []
    label = rec.get("slug") or f"index_{idx}"
    props = schema["properties"]
    required_fields = schema["required"]

    for field in required_fields:
        if field not in rec:
            errors.append(f"[{label}] Thiếu trường bắt buộc: '{field}'")

    slug = rec.get("slug")
    if isinstance(slug, str):
        if not SLUG_RE.match(slug):
            errors.append(f"[{label}] 'slug' không đúng chuẩn kebab-case: '{slug}'")
        if slug in seen_slugs:
            errors.append(f"[{label}] Trùng lặp 'slug': '{slug}'")
        seen_slugs.add(slug)

    single_enum_fields = [
        "scope",
        "provider_type",
        "region",
        "scholarship_type",
        "value_type",
        "application_method",
        "status",
        "source_type",
        "review_status",
    ]
    for field in single_enum_fields:
        val = rec.get(field)
        allowed = props[field]["enum"]
        if val not in allowed:
            errors.append(
                f"[{label}] '{field}' có giá trị không hợp lệ '{val}'. Cho phép: {allowed}"
            )

    array_enum_fields = [
        "target_stage",
        "academic_fields",
        "target_tags",
        "education_level",
        "benefits",
    ]
    for field in array_enum_fields:
        arr = rec.get(field)
        if not isinstance(arr, list):
            errors.append(f"[{label}] '{field}' phải là mảng (list)")
            continue
        if props[field].get("minItems", 0) > len(arr):
            errors.append(f"[{label}] '{field}' không được để mảng rỗng")
        allowed = props[field]["items"]["enum"]
        for item in arr:
            if item not in allowed:
                errors.append(
                    f"[{label}] Phần tử '{item}' trong '{field}' không nằm trong danh mục chuẩn: {allowed}"
                )

    v_min = rec.get("value_min_vnd")
    v_max = rec.get("value_max_vnd")
    if v_min is not None and (not isinstance(v_min, int) or v_min < 0):
        errors.append(f"[{label}] 'value_min_vnd' phải là số nguyên >= 0 hoặc null")
    if v_max is not None and (not isinstance(v_max, int) or v_max < 0):
        errors.append(f"[{label}] 'value_max_vnd' phải là số nguyên >= 0 hoặc null")
    if isinstance(v_min, int) and isinstance(v_max, int) and v_min > v_max:
        errors.append(
            f"[{label}] 'value_min_vnd' ({v_min}) đang lớn hơn 'value_max_vnd' ({v_max})"
        )

    pct = rec.get("tuition_coverage_pct")
    if pct is not None and (not isinstance(pct, int) or not (0 <= pct <= 100)):
        errors.append(
            f"[{label}] 'tuition_coverage_pct' phải nằm trong khoảng 0..100 hoặc null"
        )

    for str_field, max_len in (
        ("title", 140),
        ("value_display_text", 110),
        ("short_description", 240),
    ):
        val = rec.get(str_field, "")
        if isinstance(val, str) and len(val) > max_len:
            errors.append(
                f"[{label}] '{str_field}' dài {len(val)} ký tự (tối đa {max_len})"
            )

    for opt_str_field in ("renewal_condition", "obligation_commitment", "detailed_description"):
        opt_val = rec.get(opt_str_field)
        if opt_val is not None and not isinstance(opt_val, str):
            errors.append(
                f"[{label}] '{opt_str_field}' phải là chuỗi hoặc null"
            )

    steps = rec.get("application_steps")
    if steps is not None:
        if isinstance(steps, list):
            for s_idx, step in enumerate(steps):
                if not isinstance(step, str) or not step.strip():
                    errors.append(
                        f"[{label}] application_steps[{s_idx}] phải là chuỗi khác rỗng"
                    )
        elif not isinstance(steps, str):
            errors.append(
                f"[{label}] 'application_steps' phải là mảng chuỗi, chuỗi Markdown hoặc null"
            )

    apply_url = rec.get("apply_url")
    if apply_url is not None:
        if not isinstance(apply_url, str) or not is_valid_https_url(apply_url):
            errors.append(
                f"[{label}] 'apply_url' phải là URL hợp lệ hoặc null (hiện tại: '{apply_url}')"
            )

    tiers = rec.get("value_tiers", [])
    if not isinstance(tiers, list):
        errors.append(f"[{label}] 'value_tiers' phải là mảng")
    else:
        for t_idx, tier in enumerate(tiers):
            if not isinstance(tier, dict):
                errors.append(f"[{label}] value_tiers[{t_idx}] phải là object")
                continue
            for req_k in ("tier_name", "value_text", "condition_text"):
                if not tier.get(req_k):
                    errors.append(
                        f"[{label}] value_tiers[{t_idx}] thiếu '{req_k}'"
                    )

    crit = rec.get("eligibility_criteria")
    if not isinstance(crit, dict):
        errors.append(f"[{label}] 'eligibility_criteria' phải là JSON object")
    else:
        req_crit_keys = props["eligibility_criteria"]["required"]
        for ck in req_crit_keys:
            if ck not in crit:
                errors.append(
                    f"[{label}] 'eligibility_criteria' thiếu khóa bắt buộc '{ck}'"
                )
        hsg = crit.get("hsg_level")
        if hsg not in ("quoc_te", "quoc_gia", "tinh", None):
            errors.append(
                f"[{label}] 'eligibility_criteria.hsg_level' không hợp lệ: '{hsg}'"
            )

    for d_field in ("open_date", "deadline_date", "verified_at"):
        d_val = rec.get(d_field)
        if d_val is not None:
            if not isinstance(d_val, str) or not is_iso_date(d_val):
                errors.append(
                    f"[{label}] '{d_field}' phải có định dạng YYYY-MM-DD (hiện tại: '{d_val}')"
                )

    src_url = rec.get("source_url", "")
    if not isinstance(src_url, str) or not is_valid_https_url(src_url):
        errors.append(f"[{label}] 'source_url' không phải URL hợp lệ: '{src_url}'")

    return errors


def export_to_csv(records: list[dict], csv_path: Path) -> None:
    fieldnames = [
        "slug",
        "title",
        "scope",
        "region",
        "academic_fields",
        "provider_type",
        "provider_name",
        "university_codes",
        "university_names",
        "destination_country",
        "academic_year",
        "target_stage",
        "scholarship_type",
        "applicable_majors",
        "value_type",
        "currency",
        "value_min_vnd",
        "value_max_vnd",
        "tuition_coverage_pct",
        "value_display_text",
        "duration",
        "tiers_count",
        "application_method",
        "has_detailed_description",
        "has_application_steps",
        "apply_url",
        "deadline_date",
        "has_renewal_condition",
        "has_obligation_commitment",
        "status",
        "source_url",
        "review_status",
        "verified_by",
    ]
    with csv_path.open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        for r in records:
            writer.writerow(
                {
                    "slug": r.get("slug", ""),
                    "title": r.get("title", ""),
                    "scope": r.get("scope", ""),
                    "region": r.get("region", ""),
                    "academic_fields": "|".join(r.get("academic_fields", [])),
                    "provider_type": r.get("provider_type", ""),
                    "provider_name": r.get("provider_name", ""),
                    "university_codes": "|".join(r.get("university_codes", [])),
                    "university_names": "|".join(r.get("university_names", [])),
                    "destination_country": r.get("destination_country", ""),
                    "academic_year": r.get("academic_year", ""),
                    "target_stage": "|".join(r.get("target_stage", [])),
                    "scholarship_type": r.get("scholarship_type", ""),
                    "applicable_majors": "|".join(r.get("applicable_majors", [])),
                    "value_type": r.get("value_type", ""),
                    "currency": r.get("currency", ""),
                    "value_min_vnd": r.get("value_min_vnd", ""),
                    "value_max_vnd": r.get("value_max_vnd", ""),
                    "tuition_coverage_pct": r.get("tuition_coverage_pct", ""),
                    "value_display_text": r.get("value_display_text", ""),
                    "duration": r.get("duration", ""),
                    "tiers_count": len(r.get("value_tiers", [])),
                    "application_method": r.get("application_method", ""),
                    "has_detailed_description": "Có"
                    if r.get("detailed_description")
                    else "Không",
                    "has_application_steps": "Có"
                    if r.get("application_steps")
                    else "Không",
                    "apply_url": r.get("apply_url") or "",
                    "deadline_date": r.get("deadline_date") or "",
                    "has_renewal_condition": "Có"
                    if r.get("renewal_condition")
                    else "Không",
                    "has_obligation_commitment": "Có"
                    if r.get("obligation_commitment")
                    else "Không",
                    "status": r.get("status", ""),
                    "source_url": r.get("source_url", ""),
                    "review_status": r.get("review_status", ""),
                    "verified_by": r.get("verified_by", ""),
                }
            )


def print_summary(records: list[dict]) -> None:
    scope_counts = Counter(r["scope"] for r in records)
    region_counts = Counter(r["region"] for r in records)
    type_counts = Counter(r["scholarship_type"] for r in records)
    review_counts = Counter(r["review_status"] for r in records)
    stage_counts: Counter[str] = Counter()
    field_counts: Counter[str] = Counter()
    uni_codes: set[str] = set()
    renewal_cnt = 0
    commitment_cnt = 0
    detailed_cnt = 0
    steps_cnt = 0
    apply_url_cnt = 0

    for r in records:
        for st in r.get("target_stage", []):
            stage_counts[st] += 1
        for af in r.get("academic_fields", []):
            field_counts[af] += 1
        for code in r.get("university_codes", []):
            if code != "ALL":
                uni_codes.add(code)
        if r.get("renewal_condition"):
            renewal_cnt += 1
        if r.get("obligation_commitment"):
            commitment_cnt += 1
        if r.get("detailed_description"):
            detailed_cnt += 1
        if r.get("application_steps"):
            steps_cnt += 1
        if r.get("apply_url"):
            apply_url_cnt += 1

    print("=" * 72)
    print(" KẾT QUẢ KIỂM TRA BỘ DỮ LIỆU MẪU HỌC BỔNG (SPRINT 1 - HOCGI.VN)")
    print("=" * 72)
    print(f"- Tổng số bản ghi mẫu          : {len(records)} bản ghi (Yêu cầu PM: >= 10)")
    print(f"- Số trường ĐH trong nước phủ  : {len(uni_codes)} trường ({sorted(uni_codes)})")
    print(f"- Phân bổ theo Khu vực (region): {dict(region_counts)}")
    print(f"- Phân bổ theo Khối ngành      : {dict(field_counts)}")
    print(f"- Phân bổ theo Phạm vi (scope) : {dict(scope_counts)}")
    print(f"- Phân bổ theo Đối tượng       : {dict(stage_counts)}")
    print(f"- Phân bổ theo Loại học bổng   : {dict(type_counts)}")
    print(f"- Có điều kiện duy trì / cam kết: {renewal_cnt} duy trì | {commitment_cnt} cam kết công tác")
    print(f"- Mô tả sâu / HD apply / Link  : {detailed_cnt} chi tiết | {steps_cnt} HD từng bước | {apply_url_cnt} apply_url riêng")
    print(f"- Trạng thái kiểm chứng        : {dict(review_counts)}")
    print("=" * 72)


def main() -> int:
    configure_console_utf8()

    if not SCHEMA_PATH.exists():
        print(f"[LỖI] Không tìm thấy file schema: {SCHEMA_PATH}", file=sys.stderr)
        return 1
    if not SAMPLE_JSON_PATH.exists():
        print(f"[LỖI] Không tìm thấy file dữ liệu mẫu: {SAMPLE_JSON_PATH}", file=sys.stderr)
        return 1

    schema = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))
    records = json.loads(SAMPLE_JSON_PATH.read_text(encoding="utf-8"))

    if not isinstance(records, list):
        print("[LỖI] File dữ liệu mẫu phải là một mảng JSON.", file=sys.stderr)
        return 1

    all_errors: list[str] = []
    seen_slugs: set[str] = set()

    for idx, rec in enumerate(records):
        all_errors.extend(validate_record(idx, rec, schema, seen_slugs))

    if all_errors:
        print(f"[FAILED] Phát hiện {len(all_errors)} lỗi trong bộ dữ liệu mẫu:\n")
        for err in all_errors:
            print(f"  - {err}")
        return 1

    print_summary(records)
    export_to_csv(records, SAMPLE_CSV_PATH)
    print(f"[PASSED] 0 lỗi! Đã đồng bộ CSV tại: {SAMPLE_CSV_PATH.relative_to(ROOT_DIR)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
