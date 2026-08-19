import random
from pathlib import Path
from datetime import datetime, timedelta

import numpy as np
import pandas as pd


SEED = 42
NUM_WEB_EVENTS = 15000

random.seed(SEED)
np.random.seed(SEED)

DATA_DIR = Path("data/generated")

CUSTOMERS_FILE = DATA_DIR / "customers.parquet"
PRODUCTS_FILE = DATA_DIR / "products.parquet"
OUTPUT_FILE = DATA_DIR / "web_events.parquet"
EVENT_TYPES = [
    "page_view",
    "search",
    "product_view",
    "wishlist",
    "add_to_cart",
    "remove_from_cart",
    "checkout",
    "purchase",
]
EVENT_PROBABILITIES = [
    0.18,  # page_view
    0.10,  # search
    0.35,  # product_view
    0.05,  # wishlist
    0.15,  # add_to_cart
    0.03,  # remove_from_cart
    0.08,  # checkout
    0.06,  # purchase
]
DEVICES = ["Mobile", "Desktop", "Tablet"]
DEVICE_PROBABILITIES = [0.60, 0.34, 0.06]

TRAFFIC_SOURCES = [
    "Direct",
    "Organic Search",
    "Paid Search",
    "Social",
    "Email",
    "Referral",
]

TRAFFIC_SOURCE_PROBABILITIES = [
    0.20,
    0.27,
    0.17,
    0.13,
    0.14,
    0.09,
]
CATEGORY_AFFINITY_COLUMNS = {
    "Electronics": "electronics_affinity",
    "Sports & Fitness": "sports_fitness_affinity",
    "Fashion": "fashion_affinity",
    "Beauty": "beauty_affinity",
    "Home & Kitchen": "home_kitchen_affinity",
    "Grocery": "grocery_affinity",
    "Pet Supplies": "pet_supplies_affinity",
}
def generate_web_events():
    customers = pd.read_parquet(CUSTOMERS_FILE)
    products = pd.read_parquet(PRODUCTS_FILE)

    active_products = products[products["is_active"]].copy()

    products_by_category = {
        category: group.reset_index(drop=True)
        for category, group in active_products.groupby("category")
    }

    events = []
    customer_weights = (
        0.25 + customers["engagement_level"].astype(float)
    )

    customer_weights = (
        customer_weights / customer_weights.sum()
    )

    for i in range(1, NUM_WEB_EVENTS + 1):

        customer_index = np.random.choice(
            customers.index,
            p=customer_weights
        )

        customer = customers.loc[customer_index]
        affinity_scores = np.array([
            float(customer[CATEGORY_AFFINITY_COLUMNS[category]])
            for category in CATEGORY_AFFINITY_COLUMNS
        ])

        affinity_scores = affinity_scores / affinity_scores.sum()

        event_category = np.random.choice(
            list(CATEGORY_AFFINITY_COLUMNS.keys()),
            p=affinity_scores
        )
        category_products = products_by_category[event_category]

        product = category_products.sample(n=1).iloc[0]
        event_type = np.random.choice(
            EVENT_TYPES,
            p=EVENT_PROBABILITIES
        )
        device_type = np.random.choice(
            DEVICES,
            p=DEVICE_PROBABILITIES
        )

        traffic_source = np.random.choice(
            TRAFFIC_SOURCES,
            p=TRAFFIC_SOURCE_PROBABILITIES
        )
        days_ago = random.randint(0, 179)
        seconds_ago = random.randint(0, 86399)

        event_timestamp = (
            datetime.now()
            - timedelta(days=days_ago, seconds=seconds_ago)
        )
        session_number = random.randint(1, 4000)

        session_id = f"SES{session_number:06d}"
        event = {
            "event_id": f"WE{i:08d}",
            "customer_id": customer["customer_id"],
            "session_id": session_id,
            "product_id": product["product_id"],
            "event_type": event_type,
            "event_timestamp": event_timestamp,
            "device_type": device_type,
            "traffic_source": traffic_source,
            "category": product["category"],
            "subcategory": product["subcategory"],
            "brand": product["brand"],
        }

        events.append(event)
    df = pd.DataFrame(events)

    df = df.sort_values(
        "event_timestamp"
    ).reset_index(drop=True)

    df.to_parquet(
        OUTPUT_FILE,
        index=False
    )

    print(f"Generated {len(df):,} web events.")
    print(f"Saved to: {OUTPUT_FILE}")

    return df
if __name__ == "__main__":
    generate_web_events()