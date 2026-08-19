import random
from pathlib import Path
from datetime import datetime, timedelta

import numpy as np
import pandas as pd


SEED = 42
NUM_CAMPAIGNS = 20

random.seed(SEED)
np.random.seed(SEED)

DATA_DIR = Path("data/generated")
OUTPUT_FILE = DATA_DIR / "campaigns.parquet"
CATEGORIES = [
    "Electronics",
    "Sports & Fitness",
    "Fashion",
    "Beauty",
    "Home & Kitchen",
    "Grocery",
    "Pet Supplies",
]

CAMPAIGN_CHANNELS = [
    "Email",
    "Push",
    "Display",
    "SMS",
    "Sponsored Product",
]

CAMPAIGN_TYPES = [
    "Product Promotion",
    "Category Promotion",
    "Retention",
    "Reactivation",
]
def generate_campaigns():
    campaigns = []

    for i in range(1, NUM_CAMPAIGNS + 1):
        campaign_id = f"CMP{i:05d}"

        target_category = random.choice(CATEGORIES)
        channel = random.choice(CAMPAIGN_CHANNELS)
        campaign_type = random.choice(CAMPAIGN_TYPES)

        days_ago = random.randint(30, 300)

        start_date = (
            datetime.now() - timedelta(days=days_ago)
        ).date()

        duration_days = random.choice([14, 21, 30, 45])

        end_date = (
            start_date + timedelta(days=duration_days)
        )

        budget = round(
            float(np.random.uniform(15000, 150000)),
            2
        )

        campaign_name = (
            f"{target_category} Campaign {i:02d}"
        )

        status = (
            "Completed"
            if end_date < datetime.now().date()
            else "Active"
        )
        campaign = {
            "campaign_id": campaign_id,
            "campaign_name": campaign_name,
            "campaign_type": campaign_type,
            "target_category": target_category,
            "channel": channel,
            "start_date": start_date,
            "end_date": end_date,
            "budget": budget,
            "status": status,
        }

        campaigns.append(campaign)
    df = pd.DataFrame(campaigns)

    df.to_parquet(
        OUTPUT_FILE,
        index=False
    )

    print(f"Generated {len(df):,} campaigns.")
    print(f"Saved to: {OUTPUT_FILE}")

    return df
if __name__ == "__main__":
    generate_campaigns()