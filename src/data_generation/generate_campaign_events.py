from pathlib import Path
from datetime import datetime, timedelta
import random

import numpy as np
import pandas as pd


random.seed(42)
np.random.seed(42)


DATA_DIR = Path("data/generated")

CUSTOMERS_FILE = DATA_DIR / "customers.parquet"
PRODUCTS_FILE = DATA_DIR / "products.parquet"
CAMPAIGNS_FILE = DATA_DIR / "campaigns.parquet"
OUTPUT_FILE = DATA_DIR / "campaign_events.parquet"

NUM_CAMPAIGN_EVENTS = 25000


CATEGORY_AFFINITY_COLUMNS = {
    "Electronics": "electronics_affinity",
    "Sports & Fitness": "sports_fitness_affinity",
    "Fashion": "fashion_affinity",
    "Beauty": "beauty_affinity",
    "Home & Kitchen": "home_kitchen_affinity",
    "Grocery": "grocery_affinity",
    "Pet Supplies": "pet_supplies_affinity",
}
def generate_campaign_events():
    customers = pd.read_parquet(CUSTOMERS_FILE)
    products = pd.read_parquet(PRODUCTS_FILE)
    campaigns = pd.read_parquet(CAMPAIGNS_FILE)

    active_products = products[products["is_active"]].copy()

    products_by_category = {
        category: group.reset_index(drop=True)
        for category, group in active_products.groupby("category")
    }

    campaign_events = []
    for i in range(1, NUM_CAMPAIGN_EVENTS + 1):

        campaign = campaigns.sample(n=1).iloc[0]

        target_category = campaign["target_category"]
        affinity_column = CATEGORY_AFFINITY_COLUMNS[target_category]

        customer_scores = (
            0.65 * customers[affinity_column].astype(float)
            + 0.35 * customers["engagement_level"].astype(float)
        )

        customer_scores = (
            customer_scores / customer_scores.sum()
        )

        customer_index = np.random.choice(
            customers.index,
            p=customer_scores
        )

        customer = customers.loc[customer_index]
        category_products = products_by_category[target_category]
        product = category_products.sample(n=1).iloc[0]
        affinity = float(customer[affinity_column])
        engagement = float(customer["engagement_level"])
        click_probability = min(
            0.03
            + 0.15 * affinity
            + 0.10 * engagement,
            0.40
        )
        conversion_probability = min(
            0.01
            + 0.10 * affinity
            + 0.08 * engagement,
            0.30
        )
        random_value = random.random()

        if random_value < conversion_probability:
            event_type = "conversion"

        elif random_value < conversion_probability + click_probability:
            event_type = "click"

        else:
            event_type = "impression"
        start_date = pd.Timestamp(campaign["start_date"])
        end_date = pd.Timestamp(campaign["end_date"])

        campaign_seconds = int(
            (end_date - start_date).total_seconds()
        )

        random_seconds = random.randint(
            0,
            max(campaign_seconds, 1)
        )

        event_timestamp = (
            start_date
            + timedelta(seconds=random_seconds)
        )
        if event_type == "conversion":
            quantity = random.choice([1, 1, 1, 2])
            revenue = round(
                float(product["unit_price"]) * quantity,
                2
            )
        else:
            revenue = 0.0
        campaign_event = {
            "campaign_event_id": f"CE{i:08d}",
            "campaign_id": campaign["campaign_id"],
            "customer_id": customer["customer_id"],
            "product_id": product["product_id"],
            "event_type": event_type,
            "event_timestamp": event_timestamp,
            "channel": campaign["channel"],
            "target_category": target_category,
            "revenue": revenue,
        }

        campaign_events.append(campaign_event)
    df = pd.DataFrame(campaign_events)

    df = df.sort_values(
        "event_timestamp"
    ).reset_index(drop=True)

    df.to_parquet(
        OUTPUT_FILE,
        index=False
    )

    print(f"Generated {len(df):,} campaign events.")
    print(f"Saved to: {OUTPUT_FILE}")

    return df
if __name__ == "__main__":
    generate_campaign_events()