import random
from pathlib import Path

import numpy as np
import pandas as pd
from faker import Faker

fake = Faker("en_US")

SEED = 42
NUM_CUSTOMERS = 1000

random.seed(SEED)
np.random.seed(SEED)
Faker.seed(SEED)

OUTPUT_DIR = Path("data/generated")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

STATES_AND_CITIES = {
    "TX": ["Dallas", "Austin", "Houston"],
    "CA": ["Los Angeles", "San Diego", "San Jose"],
    "NY": ["New York", "Buffalo", "Rochester"],
    "FL": ["Miami", "Orlando", "Tampa"],
    "IL": ["Chicago", "Naperville", "Aurora"],
    "WA": ["Seattle", "Bellevue", "Tacoma"],
    "NJ": ["Jersey City", "Newark", "Edison"],
    "GA": ["Atlanta", "Savannah", "Augusta"],
    "NC": ["Charlotte", "Raleigh", "Durham"],
    "VA": ["Arlington", "Richmond", "Tysons"],
}
LOYALTY_TIERS = ["Bronze", "Silver", "Gold", "Platinum"]
LOYALTY_PROBABILITIES = [0.45, 0.30, 0.18, 0.07]
CHANNELS = ["Web", "Mobile", "Store"]
CHANNEL_PROBABILITIES = [0.38, 0.44, 0.18]
CATEGORIES = [
    "Electronics",
    "Sports & Fitness",
    "Fashion",
    "Beauty",
    "Home & Kitchen",
    "Grocery",
    "Pet Supplies",
]
def generate_customers():
    customers = []

    for i in range(1, NUM_CUSTOMERS + 1):
        customer_id = f"C{i:06d}"

        first_name = fake.first_name()
        last_name = fake.last_name()

        state = random.choice(list(STATES_AND_CITIES.keys()))
        city = random.choice(STATES_AND_CITIES[state])

        age = int(np.clip(np.random.normal(39, 13), 18, 80))

        loyalty_tier = np.random.choice(
            LOYALTY_TIERS,
            p=LOYALTY_PROBABILITIES
        )

        preferred_channel = np.random.choice(
            CHANNELS,
            p=CHANNEL_PROBABILITIES
        )
        category_affinities = {
            category: round(float(np.random.beta(2, 2)), 4)
            for category in CATEGORIES
        }

        favorite_category = random.choice(CATEGORIES)

        category_affinities[favorite_category] = round(
            float(np.random.uniform(0.75, 0.98)),
            4
        )

        engagement_level = round(
            float(np.random.beta(2.5, 1.8)),
            4
        )

        discount_sensitivity = round(
            float(np.random.beta(2, 2)),
            4
        )
        customer = {
            "customer_id": customer_id,
            "first_name": first_name,
            "last_name": last_name,
            "email": f"{first_name}.{last_name}.{i}@example.com".lower().replace(" ", ""),
            "age": age,
            "city": city,
            "state": state,
            "loyalty_tier": loyalty_tier,
            "preferred_channel": preferred_channel,
            "favorite_category": favorite_category,
            "engagement_level": engagement_level,
            "discount_sensitivity": discount_sensitivity,
        }
        for category, affinity in category_affinities.items():
            column_name = (
                category.lower()
                .replace(" & ", "_")
                .replace(" ", "_")
                + "_affinity"
            )

            customer[column_name] = affinity

        customers.append(customer)
        df = pd.DataFrame(customers)

    output_file = OUTPUT_DIR / "customers.parquet"
    df.to_parquet(output_file, index=False)

    print(f"Generated {len(df):,} customers.")
    print(f"Saved to: {output_file}")

    return df
if __name__ == "__main__":
    generate_customers()