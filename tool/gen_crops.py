#!/usr/bin/env python3
"""Writes assets/crops.json. Edit the table below, then run this script.

Months are written for the base zone (central Korea); other zones are derived
by shifting them. They are rough guides, not measured local data.
"""
import json
import pathlib

# id | English | Korean | family | spacing cm | sun | cycles | good | bad
# cycle = KIND:sow/transplant/harvest, KIND is S (spring-summer), F (autumn)
# or W (planted in autumn, picked the next year). "-" means not applicable.
TABLE = """
tomato|Tomato|토마토|nightshade|50|full|S:2-3/5/7-9|basil,marigold,carrot,parsley|potato,fennel,cabbage,corn
cherry_tomato|Cherry tomato|방울토마토|nightshade|45|full|S:2-3/5/7-9|basil,marigold,chive|potato,fennel
pepper|Chili pepper|고추|nightshade|40|full|S:2-3/5/7-10|basil,carrot,marigold|fennel
bell_pepper|Bell pepper|파프리카|nightshade|45|full|S:2-3/5/7-10|basil,onion|fennel
eggplant|Eggplant|가지|nightshade|60|full|S:2-3/5/7-9|bush_bean,marigold|fennel
potato|Potato|감자|nightshade|30|full|S:3-4/-/6-7|bush_bean,marigold|tomato,cucumber,pumpkin,sunflower
sweet_potato|Sweet potato|고구마|bindweed|35|full|S:-/5-6/9-10||pumpkin
cucumber|Cucumber|오이|gourd|50|full|S:4/5/6-8|bush_bean,corn,dill,radish|potato,sage
zucchini|Zucchini|애호박|gourd|80|full|S:4/5/6-9|corn,marigold,nasturtium|potato
pumpkin|Pumpkin|단호박|gourd|100|full|S:4/5/8-9|corn,pole_bean|potato,sweet_potato
watermelon|Watermelon|수박|gourd|100|full|S:4/5/7-8|radish,marigold|potato
korean_melon|Korean melon|참외|gourd|50|full|S:4/5/7-8|marigold|potato
melon|Melon|멜론|gourd|60|full|S:4/5/7-8|radish,marigold|potato
bitter_melon|Bitter melon|여주|gourd|60|full|S:4/5/7-9|bush_bean|
bush_bean|Bush bean|강낭콩|legume|20|full|S:4-5/-/6-8|corn,cucumber,carrot|onion,garlic,chive,green_onion
pole_bean|Pole bean|덩굴콩|legume|20|full|S:5/-/7-9|corn,radish|onion,garlic,beet
soybean|Soybean|콩|legume|25|full|S:5-6/-/9-10|corn|onion,garlic
pea|Pea|완두|legume|10|full|S:3/-/5-6|carrot,radish,turnip|onion,garlic,chive
peanut|Peanut|땅콩|legume|30|full|S:4-5/-/9-10|corn|
broad_bean|Broad bean|잠두|legume|25|full|W:10/-/5-6|potato,spinach|onion,garlic
corn|Sweet corn|옥수수|grass|30|full|S:4-5/-/7-8|bush_bean,pumpkin,cucumber|tomato,celery
cabbage|Cabbage|양배추|brassica|45|full|S:2-3/4/6-7;F:7/8/10-11|celery,dill,onion|strawberry,tomato
napa_cabbage|Napa cabbage|배추|brassica|40|full|S:3/4/5-6;F:8/8-9/10-11|green_onion,marigold|strawberry
broccoli|Broccoli|브로콜리|brassica|45|full|S:2-3/4/6;F:7/8/10-11|celery,onion,dill|strawberry
cauliflower|Cauliflower|콜리플라워|brassica|45|full|S:2-3/4/6;F:7/8/10-11|celery,onion|strawberry
kale|Kale|케일|brassica|35|partial|S:3/4/5-7;F:8/9/10-12|beet,onion|strawberry
kohlrabi|Kohlrabi|콜라비|brassica|25|full|S:3/4/6;F:8/9/11|onion,beet|strawberry,pepper
bok_choy|Bok choy|청경채|brassica|15|partial|S:4-5/-/5-6;F:8-9/-/10-11|onion|
mustard_greens|Mustard greens|갓|brassica|20|partial|S:4/-/5-6;F:8-9/-/10-11|onion|
radish|Korean radish|무|brassica|25|full|S:4/-/6;F:8/-/10-11|pea,lettuce|
small_radish|Radish|래디시|brassica|5|partial|S:3-5/-/4-6;F:9/-/10-11|carrot,lettuce,cucumber,pea|
young_radish|Young radish|열무|brassica|5|partial|S:4-6/-/5-7;F:8-9/-/9-10|lettuce|
turnip|Turnip|순무|brassica|15|full|S:3-4/-/5-6;F:8/-/10-11|pea|
arugula|Arugula|루콜라|brassica|10|partial|S:3-5/-/5-6;F:8-9/-/10-11|beet,carrot|
watercress|Garden cress|다닥냉이|brassica|5|partial|S:3-5/-/4-6;F:9/-/10|radish|
lettuce|Lettuce|상추|daisy|20|partial|S:3-4/4/5-6;F:8-9/9/10-11|carrot,radish,chive,strawberry|
romaine|Romaine lettuce|로메인|daisy|25|partial|S:3-4/4/5-6;F:8/9/10-11|carrot,radish|
endive|Endive|엔다이브|daisy|25|partial|S:4/5/6;F:8/9/10-11|radish|
crown_daisy|Crown daisy|쑥갓|daisy|15|partial|S:4-5/-/5-6;F:8-9/-/10-11|lettuce|
burdock|Burdock|우엉|daisy|15|full|S:4-5/-/10-11||
sunflower|Sunflower|해바라기|daisy|50|full|S:4-5/-/8-9|cucumber,corn|potato,pole_bean
marigold|Marigold|메리골드|daisy|25|full|S:3-4/5/6-10|tomato,pepper,eggplant|
chamomile|Chamomile|캐모마일|daisy|20|full|S:3-4/5/6-8|cabbage,onion|
spinach|Spinach|시금치|amaranth|10|partial|S:3-4/-/5-6;F:9-10/-/10-12|strawberry,pea,radish|
beet|Beet|비트|amaranth|10|full|S:3-4/-/6-7;F:8/-/10-11|onion,cabbage,lettuce|pole_bean
chard|Swiss chard|근대|amaranth|25|partial|S:4-5/-/6-10|onion|
amaranth|Amaranth greens|비름|amaranth|15|full|S:5-6/-/6-9||
carrot|Carrot|당근|umbel|8|full|S:3-4/-/6-7;F:7-8/-/10-11|onion,leek,pea,rosemary|dill
parsley|Parsley|파슬리|umbel|20|partial|S:3-4/5/6-10|tomato,asparagus|lettuce
celery|Celery|셀러리|umbel|30|partial|S:3/5/7-10|cabbage,leek|corn
coriander|Coriander|고수|umbel|15|partial|S:4-5/-/5-7;F:9/-/10-11|spinach|fennel
dill|Dill|딜|umbel|25|full|S:4-5/-/6-8|cabbage,cucumber|carrot
fennel|Fennel|펜넬|umbel|30|full|S:4/5/7-9||tomato,bush_bean,pepper
water_parsley|Water celery|미나리|umbel|15|partial|S:-/4-5/6-10||
onion|Onion|양파|allium|12|full|W:8-9/10-11/6|carrot,beet,lettuce|bush_bean,pea,soybean
garlic|Garlic|마늘|allium|15|full|W:-/10-11/6|tomato,carrot,strawberry|pea,bush_bean,soybean
green_onion|Green onion|대파|allium|8|full|S:3-4/6/9-11|carrot,napa_cabbage|bush_bean,pea
chive|Garlic chives|부추|allium|15|partial|S:3-4/5-6/5-9|carrot,tomato|pea,bush_bean
leek|Leek|리크|allium|15|full|S:3/5-6/10-11|carrot,celery|pea,bush_bean
shallot|Shallot|쪽파|allium|10|full|F:-/8-9/10-11|carrot|pea,bush_bean
basil|Basil|바질|mint|25|full|S:4/5/6-9|tomato,pepper|sage
perilla|Perilla|들깨(깻잎)|mint|30|partial|S:4-5/5-6/6-9|lettuce|
mint|Mint|민트|mint|40|partial|S:-/4-5/6-10|cabbage,tomato|parsley
rosemary|Rosemary|로즈메리|mint|50|full|S:-/5/6-10|carrot,sage|
sage|Sage|세이지|mint|40|full|S:3-4/5/6-9|rosemary,cabbage|cucumber
thyme|Thyme|타임|mint|25|full|S:3-4/5/6-9|cabbage,strawberry|
oregano|Oregano|오레가노|mint|30|full|S:3-4/5/6-9|pepper|
lemon_balm|Lemon balm|레몬밤|mint|40|partial|S:4/5/6-9||
nasturtium|Nasturtium|한련화|nasturtium|30|full|S:4-5/-/6-9|zucchini,cucumber,radish|
strawberry|Strawberry|딸기|rose|30|full|W:-/9-10/5-6|spinach,lettuce,thyme,garlic|cabbage,broccoli
asparagus|Asparagus|아스파라거스|asparagus|45|full|S:-/3-4/4-5|tomato,parsley,basil|onion,garlic
okra|Okra|오크라|mallow|40|full|S:5/6/7-9|pepper,basil|
mallow|Curled mallow|아욱|mallow|15|partial|S:4-6/-/5-8;F:8-9/-/9-10||
ginger|Ginger|생강|ginger|25|partial|S:-/4-5/10-11||
taro|Taro|토란|arum|40|partial|S:-/4-5/9-10||
buckwheat|Buckwheat|메밀|knotweed|5|full|S:4-5/-/6-7;F:8/-/10||
rhubarb|Rhubarb|루바브|knotweed|90|partial|S:-/3-4/5-7|cabbage|
"""

ZONES = [
    ("kr-central", "Korea central"),
    ("kr-south", "Korea south"),
    ("kr-jeju", "Jeju"),
    ("usda-3-4", "USDA 3-4"),
    ("usda-5-6", "USDA 5-6"),
    ("usda-7-8", "USDA 7-8"),
    ("usda-9-10", "USDA 9-10"),
]


def wrap(month):
    return (month - 1) % 12 + 1


def span(text):
    if text == "-":
        return None
    parts = [int(p) for p in text.split("-")]
    return parts[0], parts[-1]


def shifted(zone, kind, activity, rng):
    """Moves a base range into a zone. Warm zones: earlier in spring, later in autumn."""
    start, end = rng
    autumn = kind == "F" or (kind == "W" and activity != "harvest")
    step = 1 if autumn else -1  # direction a warmer zone moves in
    if zone in ("kr-central", "usda-5-6"):
        a = b = 0
    elif zone in ("kr-south", "usda-7-8"):
        a, b = (0, step) if autumn else (step, 0)  # widen by a month
    elif zone == "usda-3-4":
        a = b = -step
    elif zone == "kr-jeju":
        a = b = step
    else:  # usda-9-10
        a = b = 2 * step
    return {"from": wrap(start + a), "to": wrap(end + b)}


def main():
    crops = []
    for line in TABLE.strip().splitlines():
        cid, en, ko, family, spacing, sun, cycles, good, bad = line.split("|")
        calendar = {}
        for zone, _ in ZONES:
            entry = {"sow": [], "transplant": [], "harvest": []}
            for cycle in cycles.split(";"):
                kind, months = cycle.split(":")
                for activity, text in zip(entry, months.split("/")):
                    rng = span(text)
                    if rng:
                        entry[activity].append(shifted(zone, kind, activity, rng))
            calendar[zone] = entry
        crops.append({
            "id": cid, "name": en, "nameKo": ko, "family": family,
            "spacingCm": int(spacing), "sun": sun,
            "companions": [x for x in good.split(",") if x],
            "antagonists": [x for x in bad.split(",") if x],
            "calendar": calendar,
        })
    ids = {c["id"] for c in crops}
    assert len(ids) == len(crops), "duplicate id"
    for c in crops:
        for other in c["companions"] + c["antagonists"]:
            assert other in ids and other != c["id"], (c["id"], other)
    doc = {"version": 1, "zones": [{"id": i, "name": n} for i, n in ZONES], "crops": crops}
    out = pathlib.Path(__file__).resolve().parent.parent / "assets" / "crops.json"
    out.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print(len(crops), "crops", len({c["family"] for c in crops}), "families")


if __name__ == "__main__":
    main()
