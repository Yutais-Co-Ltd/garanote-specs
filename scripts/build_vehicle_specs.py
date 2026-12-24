import datetime
import json
import os
import re
import urllib.request

ENERGY_OPEN_DATA_URL = (
    "https://data.moeaboe.gov.tw/opendata/api/v1/rest/datastore/382000000A-000159-001"
)

# 1996-2026 台灣市售與經典汽機車完整車系庫（涵蓋全世代與年式）
CATALOG_1996_2026 = [
    # BMW 全車系
    ("BMW", "1 Series (116i / 118i / 120i / M135i)", 2004, 2026, "五門掀背車", "1.5L / 2.0L 渦輪增壓", "136～306 hp / 22.4～45.9 kgm", "前輪驅動／後輪驅動", "gasoline"),
    ("BMW", "2 Series Coupe / Gran Coupe (218i / 220i / M235i)", 2014, 2026, "雙門／四門跑車", "1.5L / 2.0L 渦輪增壓", "136～306 hp / 22.4～45.9 kgm", "前輪驅動／後輪驅動", "gasoline"),
    ("BMW", "2 Series Active Tourer (218i / 220i)", 2014, 2026, "豪華運動休旅車", "1.5L 渦輪 + 48V 輕油電", "136～170 hp / 23.5～28.6 kgm", "前輪驅動", "mhev"),
    ("BMW", "3 Series (318i / 320i / 330i / M340i)", 1996, 2026, "轎車／Touring 旅行車", "2.0L / 3.0L 渦輪增壓", "156～374 hp / 25.5～51.0 kgm", "後輪驅動／xDrive 四驅", "gasoline"),
    ("BMW", "4 Series (420i / 430i / M440i)", 2014, 2026, "雙門／四門／敞篷跑車", "2.0L / 3.0L 渦輪增壓", "184～374 hp / 30.6～51.0 kgm", "後輪驅動／xDrive 四驅", "gasoline"),
    ("BMW", "5 Series (520i / 523i / 528i / 530i / 540i)", 1996, 2026, "中大型豪華轎車／旅行車", "2.0L / 3.0L 渦輪增壓 + 48V", "170～381 hp / 25.5～55.1 kgm", "後輪驅動／xDrive 四驅", "mhev"),
    ("BMW", "6 Series / 6 Series GT (630i / 640i)", 2004, 2023, "雙門跑車／豪華斜背跑旅", "2.0L / 3.0L 渦輪增壓", "258～340 hp / 40.8～45.9 kgm", "後輪驅動／xDrive 四驅", "gasoline"),
    ("BMW", "7 Series (730i / 735i / 740i / 750i)", 1996, 2026, "旗艦豪華轎車", "3.0L 直列六缸渦輪 + 48V", "258～381 hp / 40.8～55.1 kgm", "後輪驅動／xDrive 四驅", "mhev"),
    ("BMW", "8 Series (840i / M850i)", 2019, 2026, "旗艦雙門／四門跑車", "3.0L / 4.4L 渦輪增壓", "333～530 hp / 51.0～76.5 kgm", "後輪驅動／xDrive 四驅", "gasoline"),
    ("BMW", "X1 (sDrive18i / sDrive20i)", 2010, 2026, "跨界休旅車", "1.5L / 2.0L 渦輪增壓", "136～204 hp / 23.5～30.6 kgm", "前輪驅動", "gasoline"),
    ("BMW", "X2 (sDrive18i / sDrive20i / M35i)", 2018, 2026, "跨界跑旅", "1.5L / 2.0L 渦輪增壓", "136～300 hp / 23.5～40.8 kgm", "前輪驅動／xDrive 四驅", "gasoline"),
    ("BMW", "X3 (xDrive20i / xDrive28i / xDrive30i / M40i)", 2004, 2026, "運動休旅車", "2.0L / 3.0L 渦輪增壓", "184～360 hp / 30.6～51.0 kgm", "xDrive 智慧四輪驅動", "gasoline"),
    ("BMW", "X4 (xDrive20i / xDrive30i / M40i)", 2014, 2026, "運動跑旅", "2.0L / 3.0L 渦輪增壓", "184～360 hp / 30.6～51.0 kgm", "xDrive 智慧四輪驅動", "gasoline"),
    ("BMW", "X5 (xDrive25d / xDrive30d / xDrive40i)", 2000, 2026, "中大型豪華休旅車", "3.0L 直列六缸渦輪 + 48V", "231～381 hp / 45.9～55.1 kgm", "xDrive 智慧四輪驅動", "mhev"),
    ("BMW", "X6 (xDrive35i / xDrive40i / M50i)", 2008, 2026, "中大型豪華跑旅", "3.0L / 4.4L 渦輪增壓", "306～530 hp / 40.8～76.5 kgm", "xDrive 智慧四輪驅動", "mhev"),
    ("BMW", "X7 (xDrive40i / M60i)", 2019, 2026, "旗艦七人座休旅車", "3.0L / 4.4L 渦輪 + 48V", "381～530 hp / 55.1～76.5 kgm", "xDrive 智慧四輪驅動", "mhev"),
    ("BMW", "Z4 (sDrive20i / sDrive30i / M40i)", 2003, 2026, "雙座敞篷跑車", "2.0L / 3.0L 渦輪增壓", "197～340 hp / 32.6～51.0 kgm", "後輪驅動", "gasoline"),
    ("BMW", "M2 / M3 / M4 / M5", 1996, 2026, "M Power 高性能跑車", "3.0L 雙渦輪／4.4L V8 雙渦輪", "343～727 hp / 37.2～102.0 kgm", "後輪驅動／M xDrive 四驅", "gasoline"),
    ("BMW", "iX1 / iX2 / iX3 / iX", 2021, 2026, "純電休旅車", "第五代 eDrive 純電動馬達", "204～523 hp / 25.5～78.0 kgm", "前輪驅動／xDrive 四驅", "electric"),
    ("BMW", "i4 / i5 / i7", 2022, 2026, "純電轎跑／旗艦轎車", "第五代 eDrive 純電動馬達", "340～659 hp / 43.8～103.5 kgm", "後輪驅動／xDrive 四驅", "electric"),

    # Mercedes-Benz
    ("Mercedes-Benz", "A-Class / B-Class (A180 / A200 / B180 / B200)", 2005, 2026, "掀背車／轎車／轎旅車", "1.3L / 2.0L 渦輪 + 48V 輕油電", "136～224 hp / 20.4～35.7 kgm", "前輪驅動", "mhev"),
    ("Mercedes-Benz", "CLA (CLA 200 / CLA 250)", 2013, 2026, "四門轎跑／五門獵跑", "1.3L / 2.0L 渦輪 + 48V 輕油電", "163～224 hp / 25.5～35.7 kgm", "前輪驅動／4MATIC 四驅", "mhev"),
    ("Mercedes-Benz", "C-Class (C180 / C200 / C250 / C300)", 1996, 2026, "轎車／旅行車", "1.5L / 2.0L 渦輪 + 48V 輕油電", "170～258 hp / 25.5～40.8 kgm", "後輪驅動", "mhev"),
    ("Mercedes-Benz", "E-Class (E200 / E250 / E300)", 1996, 2026, "中大型豪華轎車／旅行車", "2.0L 渦輪增壓 + 48V 輕油電", "204～258 hp / 32.6～40.8 kgm", "後輪驅動", "mhev"),
    ("Mercedes-Benz", "S-Class (S350d / S450 / S500)", 1996, 2026, "旗艦豪華轎車", "3.0L 直列六缸渦輪 + 48V", "313～435 hp / 51.0～61.2 kgm", "後輪驅動／4MATIC 四驅", "mhev"),
    ("Mercedes-Benz", "GLA / GLB (GLA 180 / GLA 200 / GLB 200)", 2014, 2026, "跨界休旅車／5+2座休旅", "1.3L / 2.0L 渦輪 + 48V 輕油電", "136～224 hp / 20.4～35.7 kgm", "前輪驅動／4MATIC 四驅", "mhev"),
    ("Mercedes-Benz", "GLC (GLC 200 / GLC 250 / GLC 300)", 2016, 2026, "運動休旅車／跑旅", "2.0L 渦輪增壓 + 48V 輕油電", "204～258 hp / 32.6～40.8 kgm", "4MATIC 全時四驅", "mhev"),
    ("Mercedes-Benz", "GLE (GLE 300d / GLE 350d / GLE 450)", 2016, 2026, "中大型豪華休旅車", "2.0L 柴油／3.0L 汽油 + 48V", "269～381 hp / 51.0～56.1 kgm", "4MATIC 全時四驅", "mhev"),

    # Audi / VW / Volvo / Porsche / Tesla
    ("Audi", "A3 / A4 / A5 / A6", 1996, 2026, "掀背車／轎車／旅行車", "1.5L / 2.0L TFSI 渦輪增壓", "150～265 hp / 25.5～37.7 kgm", "前輪驅動／quattro 四驅", "mhev"),
    ("Audi", "Q2 / Q3 / Q5 / Q7 / Q8", 2007, 2026, "豪華運動休旅車", "1.5L / 2.0L / 3.0L TFSI 渦輪", "150～340 hp / 25.5～51.0 kgm", "前輪驅動／quattro 四驅", "mhev"),
    ("Volkswagen", "Polo / Golf / Touran", 1996, 2026, "掀背車／旅行車／MPV", "1.0L / 1.5L eTSI / 2.0L TSI", "110～245 ps / 20.4～37.7 kgm", "前輪驅動", "mhev"),
    ("Volkswagen", "T-Cross / T-Roc / Tiguan", 2009, 2026, "跨界休旅／家庭休旅車", "1.0L / 1.5L / 2.0L TSI 渦輪", "110～245 ps / 20.4～37.7 kgm", "前輪驅動／4MOTION 四驅", "gasoline"),
    ("Volvo", "XC40 / XC60 / XC90", 2003, 2026, "豪華休旅車", "2.0L 渦輪增壓 + 48V 輕油電", "197～300 hp / 30.6～42.8 kgm", "前輪驅動／AWD 全時四驅", "mhev"),
    ("Porsche", "Macan / Cayenne / 911 / Taycan", 1996, 2026, "豪華跑旅／雙門跑車／純電跑車", "2.0L / 2.9L / 3.0L 渦輪／純電", "265～761 hp / 40.8～107.1 kgm", "後輪驅動／全時四輪驅動", "gasoline"),
    ("Tesla", "Model 3 / Model Y / Model S / Model X", 2017, 2026, "純電轎車／純電休旅車", "單馬達後驅／雙馬達全輪驅動", "283～1020 hp / 42.8～142.8 kgm", "後輪驅動／全輪驅動", "electric"),

    # 日系與國產主流（涵蓋 1996-2026 經典世代）
    ("Toyota", "Tercel / Vios / Yaris", 1996, 2026, "小型轎車／都會掀背車", "1.3L / 1.5L 自然進氣", "88～107 ps / 12.1～14.3 kgm", "前輪驅動", "gasoline"),
    ("Toyota", "Corolla Altis / Corolla Cross", 2001, 2026, "中型轎車／跨界休旅車", "1.8L 汽油／1.8L Hybrid 油電", "122～140 ps / 14.5～17.5 kgm", "前輪驅動", "hybrid"),
    ("Toyota", "Camry / RAV4", 1996, 2026, "中大型轎車／家庭休旅車", "2.0L / 2.5L 汽油／2.5L Hybrid", "136～222 ps / 19.5～22.5 kgm", "前輪驅動／E-Four 四驅", "hybrid"),
    ("Lexus", "UX / NX / RX / ES / IS", 1998, 2026, "豪華跨界／休旅／轎車", "2.0L / 2.5L 汽油／Hybrid 油電", "173～371 ps / 20.8～27.5 kgm", "前輪驅動／後輪驅動／AWD", "hybrid"),
    ("Honda", "Civic / Accord / Fit", 1996, 2026, "轎車／掀背車", "1.5L / 1.8L / 2.0L e:HEV 油電", "115～240 hp / 14.7～29.3 kgm", "前輪驅動", "ehev"),
    ("Honda", "CR-V / HR-V", 1997, 2026, "家庭休旅車／跨界休旅", "1.5L 渦輪／1.5L / 2.0L 自然進氣", "121～193 ps / 14.8～24.8 kgm", "前輪驅動", "gasoline"),
    ("Nissan", "March / Tiida / Sentra / Cefiro", 1996, 2026, "都會掀背／中型／中大型轎車", "1.3L / 1.6L / 2.0L / 3.0L V6", "75～220 hp / 10.8～28.5 kgm", "前輪驅動", "gasoline"),
    ("Nissan", "Kicks / X-Trail", 2003, 2026, "跨界休旅／中型休旅車", "1.5L / 1.6L / 1.5T e-POWER", "124～213 hp / 15.0～33.7 kgm", "前輪驅動／e-4ORCE 四驅", "gasoline"),
    ("Mazda", "Mazda2 / Mazda3 / Mazda6 / Isamu", 1998, 2026, "掀背車／轎車／旅行車", "1.5L / 2.0L / 2.5L SKYACTIV-G", "106～194 ps / 14.8～26.3 kgm", "前輪驅動", "gasoline"),
    ("Mazda", "CX-3 / CX-30 / CX-5 / CX-60 / CX-9", 2013, 2026, "跨界休旅／運動休旅車", "2.0L / 2.5L / 3.3L 渦輪", "156～284 ps / 20.8～45.9 kgm", "前輪驅動／後驅／AWD", "gasoline"),
    ("Ford", "Tierra / Focus / Mondeo", 1996, 2026, "掀背車／轎車／旅行車", "1.5L EcoBoost 渦輪／2.0L", "106～240 ps / 14.8～35.2 kgm", "前輪驅動", "gasoline"),
    ("Ford", "Kuga / Territory", 2013, 2026, "家庭休旅車", "1.5T 渦輪／1.5T Per4mance Hybrid", "180～245 ps / 26.3～32.1 kgm", "前輪驅動／AWD 四驅", "hybrid"),
    ("Mitsubishi", "Lancer / Colt Plus / Zinger / Outlander", 1996, 2026, "轎車／掀背／商旅／休旅車", "1.5L / 1.6L / 1.8L / 2.4L", "110～168 ps / 14.5～22.4 kgm", "前輪驅動／後驅／四驅", "gasoline"),
    ("Subaru", "Impreza / WRX / Levorg / Forester / Outback", 1996, 2026, "性能房車／旅行車／休旅車", "2.0L / 2.4L / 2.5L 水平對臥", "156～275 ps / 20.0～35.7 kgm", "SAWD 對稱式全時四驅", "gasoline"),
    ("Suzuki", "Swift / Ignis / Jimny / Vitara", 1996, 2026, "都會小車／越野車／跨界休旅", "1.2L / 1.4T 輕油電／1.5L", "83～129 ps / 11.0～23.9 kgm", "前輪驅動／ALLGRIP 四驅", "mhev"),
    ("Hyundai", "Elantra / Venue / Tucson L / Custin / Santa Fe", 2001, 2026, "轎車／跨界／休旅／MPV", "1.6L / 1.6T 渦輪油電／2.2L 柴油", "123～230 ps / 15.7～45.0 kgm", "前輪驅動／HTRAC 四驅", "hybrid"),
    ("Kia", "Picanto / Stonic / Ceed / Sportage / Sorento / Carnival / EV6", 2005, 2026, "都會小車／休旅／MPV／純電", "1.2L / 1.6T 渦輪／油電／純電", "84～325 hp / 12.0～61.7 kgm", "前輪驅動／四輪驅動", "gasoline"),
    ("MG", "ZS / HS / MG4", 2022, 2026, "跨界休旅／家庭休旅／純電掀背", "1.5L / 1.5T 渦輪 / PHEV / 純電", "114～291 ps / 15.3～49.0 kgm", "前輪驅動／後輪驅動", "gasoline"),
    ("Luxgen", "U6 / URX / n7", 2013, 2026, "斜背跑旅／休旅車／純電休旅", "1.8L 雙渦流渦輪／純電馬達", "202～231 hp / 30.6～34.7 kgm", "前輪驅動／後輪驅動", "gasoline"),
    ("Jaguar", "S-Type / X-Type / XF / XJ / F-Pace", 1999, 2024, "豪華轎車／運動休旅車", "2.0L 渦輪／2.5L / 3.0L V6", "200～340 hp / 25.5～45.9 kgm", "後輪驅動／AWD 全時四驅", "gasoline"),
]

BRAND_NORMALIZE = {
    "TOYOTA": "Toyota", "LEXUS": "Lexus", "HONDA": "Honda", "FORD": "Ford",
    "NISSAN": "Nissan", "MAZDA": "Mazda", "MITSUBISHI": "Mitsubishi",
    "HYUNDAI": "Hyundai", "KIA": "Kia", "BMW": "BMW",
    "MERCEDES-BENZ": "Mercedes-Benz", "BENZ": "Mercedes-Benz",
    "AUDI": "Audi", "VOLKSWAGEN": "Volkswagen", "VW": "Volkswagen",
    "VOLVO": "Volvo", "SUBARU": "Subaru", "SUZUKI": "Suzuki",
    "TESLA": "Tesla", "PORSCHE": "Porsche", "MG": "MG", "LUXGEN": "Luxgen",
    "JAGUAR": "Jaguar", "SYM": "SYM", "KYMCO": "Kymco", "YAMAHA": "Yamaha", "GOGORO": "Gogoro",
}


def fetch_energy_data():
    try:
        req = urllib.request.Request(
            ENERGY_OPEN_DATA_URL, headers={"User-Agent": "Mozilla/5.0"}
        )
        with urllib.request.urlopen(req, timeout=15) as resp:
            payload = json.loads(resp.read().decode("utf-8"))
        return payload.get("result", {}).get("records", [])
    except Exception as e:
        print(f"能源署 API 暫時無法連線（{e}），將使用內建 30 年完整基礎庫輸出。")
        return []


def main():
    merged = {}
    for brand, model, y_from, y_to, body, engine, power, drive, hint in CATALOG_1996_2026:
        key = (brand, model, "")
        merged[key] = {
            "brand": brand,
            "model": model,
            "year_from": y_from,
            "year_to": y_to,
            "body": body,
            "engine": engine,
            "power": power,
            "drive": drive,
            "variant": "",
            "power_hint": hint,
        }

    records = fetch_energy_data()
    for r in records:
        raw_brand = str(r.get("廠牌", "")).strip().upper()
        brand = BRAND_NORMALIZE.get(raw_brand)
        if not brand:
            continue
        raw_model = str(r.get("車型", "")).strip()
        if not raw_model:
            continue
        model_clean = re.split(r"[\s(/]", raw_model)[0]
        cc = str(r.get("排氣量", "")).strip()
        fuel = str(r.get("燃料種類", "")).strip()
        hint = "diesel" if "柴油" in fuel else ("electric" if "電" in fuel else "gasoline")
        key = (brand, model_clean, raw_model)
        merged[key] = {
            "brand": brand,
            "model": model_clean,
            "year_from": 2007,
            "year_to": datetime.date.today().year,
            "body": "小客車／休旅車",
            "engine": f"{cc}cc {fuel}" if cc else fuel,
            "power": "依原廠出廠規格",
            "drive": "原廠配置",
            "variant": raw_model,
            "power_hint": hint,
        }

    os.makedirs("assets", exist_ok=True)
    out_list = list(merged.values())
    out_path = os.path.join("assets", "vehicle_specs_1996_2026.json")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(out_list, f, ensure_ascii=False, indent=2)

    ver = {
        "version": datetime.date.today().strftime("%Y.%m.%d"),
        "count": len(out_list),
        "updated_at": datetime.datetime.now().isoformat(),
    }
    with open("version.json", "w", encoding="utf-8") as f:
        json.dump(ver, f, ensure_ascii=False, indent=2)

    print(f"完成！已輸出 {len(out_list)} 筆車型規格至 {out_path}（版本 {ver['version']}）")


if __name__ == "__main__":
    main()