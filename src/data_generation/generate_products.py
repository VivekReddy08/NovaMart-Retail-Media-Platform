import random
from pathlib import Path
from datetime import datetime, timedelta

import numpy as np
import pandas as pd
from faker import Faker


fake = Faker("en_US")

SEED = 42
NUM_PRODUCTS = 500

random.seed(SEED)
np.random.seed(SEED)
Faker.seed(SEED)

OUTPUT_DIR = Path("data/generated")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
CATEGORIES = {
    "Electronics": [
        "Smartphones",
        "Laptops",
        "Headphones",
        "Tablets",
        "Smart Home",
    ],
    "Sports & Fitness": [
        "Smartwatch",
        "Running Shoes",
        "Fitness Equipment",
        "Sportswear",
        "Supplements",
    ],
    "Fashion": [
        "Mens Apparel",
        "Womens Apparel",
        "Footwear",
        "Accessories",
        "Outerwear",
    ],
    "Beauty": [
        "Skincare",
        "Haircare",
        "Makeup",
        "Fragrance",
        "Personal Care",
    ],
    "Home & Kitchen": [
        "Cookware",
        "Furniture",
        "Bedding",
        "Appliances",
        "Home Decor",
    ],
    "Grocery": [
        "Snacks",
        "Beverages",
        "Pantry",
        "Organic",
        "Frozen",
    ],
    "Pet Supplies": [
        "Dog",
        "Cat",
        "Aquarium",
        "Pet Food",
        "Accessories",
    ],
}
BRANDS = [
    "Nova",
    "Apex",
    "PulseFit",
    "UrbanEdge",
    "GlowLab",
    "HomeCraft",
    "PureLife",
    "PawPrime",
    "Vertex",
    "EverPeak",
    "CoreOne",
    "Zenith",
]
CATEGORY_PRICE_RANGES = {
    "Electronics": (20, 1800),
    "Sports & Fitness": (10, 700),
    "Fashion": (8, 450),
    "Beauty": (5, 250),
    "Home & Kitchen": (8, 1200),
    "Grocery": (2, 90),
    "Pet Supplies": (3, 300),
}
def generate_products():
    products = []

    for i in range(1, NUM_PRODUCTS + 1):
        product_id = f"P{i:06d}"

        category = random.choice(list(CATEGORIES.keys()))
        subcategory = random.choice(CATEGORIES[category])
        brand = random.choice(BRANDS)

        min_price, max_price = CATEGORY_PRICE_RANGES[category]

        unit_price = round(
            float(np.random.uniform(min_price, max_price)),
            2
        )

        cost_ratio = float(np.random.uniform(0.40, 0.75))
        unit_cost = round(unit_price * cost_ratio, 2)
        model_number = random.randint(100, 9999)

        product_name = (
            f"{brand} {subcategory} {model_number}"
        )
        days_ago = random.randint(0, 1095)

        launch_date = (
            datetime.now() - timedelta(days=days_ago)
        ).date()

        is_active = random.random() < 0.95
        product = {
            "product_id": product_id,
            "product_name": product_name,
            "category": category,
            "subcategory": subcategory,
            "brand": brand,
            "unit_price": unit_price,
            "unit_cost": unit_cost,
            "launch_date": launch_date,
            "is_active": is_active,
        }

        products.append(product)
    df = pd.DataFrame(products)

    output_file = OUTPUT_DIR / "products.parquet"
    df.to_parquet(output_file, index=False)

    print(f"Generated {len(df):,} products.")
    print(f"Saved to: {output_file}")

    return df
if __name__ == "__main__":
    generate_products()