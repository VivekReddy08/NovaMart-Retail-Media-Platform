import random
from pathlib import Path
from datetime import datetime, timedelta

import numpy as np
import pandas as pd


SEED = 42
NUM_TRANSACTIONS = 5000

random.seed(SEED)
np.random.seed(SEED)

DATA_DIR = Path("data/generated")

CUSTOMERS_FILE = DATA_DIR / "customers.parquet"
PRODUCTS_FILE = DATA_DIR / "products.parquet"
OUTPUT_FILE = DATA_DIR / "transactions.parquet"
CATEGORY_AFFINITY_COLUMNS = {
    "Electronics": "electronics_affinity",
    "Sports & Fitness": "sports_fitness_affinity",
    "Fashion": "fashion_affinity",
    "Beauty": "beauty_affinity",
    "Home & Kitchen": "home_kitchen_affinity",
    "Grocery": "grocery_affinity",
    "Pet Supplies": "pet_supplies_affinity",
}
def generate_transactions():
    customers = pd.read_parquet(CUSTOMERS_FILE)
    products = pd.read_parquet(PRODUCTS_FILE)

    print(f"Loaded {len(customers):,} customers.")
    print(f"Loaded {len(products):,} products.")
    active_products = products[products["is_active"]].copy()

    products_by_category = {
        category: group.reset_index(drop=True)
        for category, group in active_products.groupby("category")
    }

    transactions = []

    for i in range(1, NUM_TRANSACTIONS + 1):
        customer = customers.sample(n=1).iloc[0]

        affinity_scores = np.array([
            float(customer[CATEGORY_AFFINITY_COLUMNS[category]])
            for category in CATEGORY_AFFINITY_COLUMNS
        ])

        affinity_scores = affinity_scores / affinity_scores.sum()

        purchased_category = np.random.choice(
            list(CATEGORY_AFFINITY_COLUMNS.keys()),
            p=affinity_scores
        )

        category_products = products_by_category[purchased_category]

        product = category_products.sample(n=1).iloc[0]
        quantity = np.random.choice(
            [1, 2, 3, 4],
            p=[0.70, 0.20, 0.08, 0.02]
        )
        discount_sensitivity = float(customer["discount_sensitivity"])

        if random.random() < discount_sensitivity:
            discount_pct = random.choice([0.05, 0.10, 0.15, 0.20])
        else:
            discount_pct = 0.0
        unit_price = float(product["unit_price"])
        unit_cost = float(product["unit_cost"])

        gross_amount = round(unit_price * int(quantity), 2)

        discount_amount = round(
            gross_amount * discount_pct,
            2
        )

        net_amount = round(
            gross_amount - discount_amount,
            2
        )

        total_cost = round(
            unit_cost * int(quantity),
            2
        )

        profit = round(
            net_amount - total_cost,
            2
        )
        preferred_channel = customer["preferred_channel"]

        if random.random() < 0.75:
            channel = preferred_channel
        else:
            channel = random.choice(["Web", "Mobile", "Store"])
        days_ago = random.randint(0, 364)

        transaction_date = (
            datetime.now() - timedelta(days=days_ago)
        )
        transaction = {
            "transaction_id": f"T{i:07d}",
            "customer_id": customer["customer_id"],
            "product_id": product["product_id"],
            "transaction_timestamp": transaction_date,
            "channel": channel,
            "quantity": int(quantity),
            "unit_price": unit_price,
            "discount_pct": discount_pct,
            "gross_amount": gross_amount,
            "discount_amount": discount_amount,
            "net_amount": net_amount,
            "total_cost": total_cost,
            "profit": profit,
            "category": product["category"],
            "subcategory": product["subcategory"],
            "brand": product["brand"],
        }

        transactions.append(transaction)
        df = pd.DataFrame(transactions)

    df = df.sort_values(
        "transaction_timestamp"
    ).reset_index(drop=True)

    df.to_parquet(OUTPUT_FILE, index=False)

    print(f"Generated {len(df):,} transactions.")
    print(f"Saved to: {OUTPUT_FILE}")

    return df
if __name__ == "__main__":
    generate_transactions()
