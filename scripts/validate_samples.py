#!/usr/bin/env python3
"""
Script kiểm tra tự động bộ dữ liệu mẫu học bổng (Sprint 1 - Team Data hocgi.vn).
- Chỉ sử dụng thư viện chuẩn của Python 3.9+ (không cần cài thêm package ngoài).
- Kiểm tra cấu trúc, trường bắt buộc, giá trị enum, logic số tiền, định dạng ngày & URL, trùng lặp slug.
- Xuất thống kê tóm tắt để Team Data dùng trong báo cáo Sprint 1.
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

    # 1. Kiểm tra trường bắt buộc
    for field in required_fields:
        if field not in rec:
            errors.append(f"[{label}] Thiếu trường bắt buộc: '{field}'")

    # 2. Kiểm tra slug duy nhất & đúng định dạng
    slug = rec.get("slug")
    if isinstance(slug, str):
        if not SLUG_RE.match(slug):
            errors.append(f"[{label}] 'slug' không đúng chuẩn kebab-case: '{slug}'")
        if slug in seen_slugs:
            errors.append(f"[{label}] Trùng lặp 'slug': '{slug}'")
        seen_slugs.add(slug)

    # 3. Kiểm tra các trường enum đơn
    single_enum_fields = [
        "scope",
        "provider_type",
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

    # 4. Kiểm tra các trường mảng enum
    array_enum_fields = ["target_stage", "target_tags", "education_level", "benefits"]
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

    # 5. Kiểm tra logic tiền tệ & phần trăm học phí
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

    # 6. Kiểm tra độ dài text hiển thị UI
    title = rec.get("title", "")
    if isinstance(title, str) and len(title) > 140:
        errors.append(f"[{label}] 'title' dài {len(title)} ký tự (tối đa 140)")
    v_disp = rec.get("value_display_text", "")
    if isinstance(v_disp, str) and len(v_disp) > 110:
        errors.append(
            f"[{label}] 'value_display_text' dài {len(v_disp)} ký tự (tối đa 110)"
        )
    short_desc = rec.get("short_description", "")
    if isinstance(short_desc, str) and len(short_desc) > 240:
        errors.append(
            f"[{label}] 'short_description' dài {len(short_desc)} ký tự (tối đa 240)"
        )

    # 7. Kiểm tra value_tiers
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

    # 8. Kiểm tra eligibility_criteria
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

    # 9. Kiểm tra định dạng ngày ISO & source_url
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
        "deadline_date",
        "has_renewal_condition",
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
                    "deadline_date": r.get("deadline_date") or "",
                    "has_renewal_condition": "Có"
                    if r.get("renewal_condition")
                    else "Không",
                    "status": r.get("status", ""),
                    "source_url": r.get("source_url", ""),
                    "review_status": r.get("review_status", ""),
                    "verified_by": r.get("verified_by", ""),
                }
            )


def print_summary(records: list[dict]) -> None:
    scope_counts = Counter(r["scope"] for r in records)
    type_counts = Counter(r["scholarship_type"] for r in records)
    method_counts = Counter(r["application_method"] for r in records)
    review_counts = Counter(r["review_status"] for r in records)
    stage_counts: Counter[str] = Counter()
    uni_set: set[str] = set()

    for r in records:
        for st in r.get("target_stage", []):
            stage_counts[st] += 1
        for u in r.get("university_names", []):
            uni_set.add(u)

    print("=" * 68)
    print(" KẾT QUẢ KIỂM TRA BỘ DỮ LIỆU MẪU HỌC BỔNG (SPRINT 1 - HOCGI.VN)")
    print("=" * 68)
    print(f"- Tổng số bản ghi mẫu         : {len(records)} bản ghi (Yêu cầu PM: >= 10)")
    print(f"- Số trường ĐH trong nước phủ : {len(uni_set)} trường (Yêu cầu PM: >= 5)")
    print(f"- Phân bổ theo Phạm vi (scope): {dict(scope_counts)}")
    print(f"- Phân bổ theo Đối tượng      : {dict(stage_counts)}")
    print(f"- Phân bổ theo Loại học bổng  : {dict(type_counts)}")
    print(f"- Phân bổ theo Cách nộp       : {dict(method_counts)}")
    print(f"- Trạng thái kiểm chứng       : {dict(review_counts)}")
    print("=" * 68)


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
        print("[LỖI] File dữ liệu mẫu phải là một mảng JSON (list of objects).", file=sys.stderr)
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
    print(f"[PASSED] 0 lỗi! Đã tự động xuất bảng phẳng CSV tại: {SAMPLE_CSV_PATH.relative_to(ROOT_DIR)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
