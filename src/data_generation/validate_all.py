from pathlib import Path

import pandas as pd


DATA_DIR = Path("data/generated")

CUSTOMERS_FILE = DATA_DIR / "customers.parquet"
PRODUCTS_FILE = DATA_DIR / "products.parquet"
TRANSACTIONS_FILE = DATA_DIR / "transactions.parquet"
WEB_EVENTS_FILE = DATA_DIR / "web_events.parquet"
CAMPAIGNS_FILE = DATA_DIR / "campaigns.parquet"
CAMPAIGN_EVENTS_FILE = DATA_DIR / "campaign_events.parquet"


def run_check(name, condition):
    if bool(condition):
        print(f"PASS  {name}")
        return True

    print(f"FAIL  {name}")
    return False


def validate_all():
    print("\n" + "=" * 65)
    print("NOVAMART RETAIL MEDIA PLATFORM - PHASE 1 VALIDATION")
    print("=" * 65)

    print("\nLoading datasets...")

    customers = pd.read_parquet(CUSTOMERS_FILE)
    products = pd.read_parquet(PRODUCTS_FILE)
    transactions = pd.read_parquet(TRANSACTIONS_FILE)
    web_events = pd.read_parquet(WEB_EVENTS_FILE)
    campaigns = pd.read_parquet(CAMPAIGNS_FILE)
    campaign_events = pd.read_parquet(CAMPAIGN_EVENTS_FILE)

    print(f"Customers:        {len(customers):,}")
    print(f"Products:         {len(products):,}")
    print(f"Transactions:     {len(transactions):,}")
    print(f"Web Events:       {len(web_events):,}")
    print(f"Campaigns:        {len(campaigns):,}")
    print(f"Campaign Events:  {len(campaign_events):,}")

    results = []

    print("\n" + "-" * 65)
    print("1. PRIMARY KEY CHECKS")
    print("-" * 65)

    results.append(
        run_check(
            "customer_id is unique",
            customers["customer_id"].is_unique,
        )
    )

    results.append(
        run_check(
            "product_id is unique",
            products["product_id"].is_unique,
        )
    )

    results.append(
        run_check(
            "transaction_id is unique",
            transactions["transaction_id"].is_unique,
        )
    )

    results.append(
        run_check(
            "event_id is unique",
            web_events["event_id"].is_unique,
        )
    )

    results.append(
        run_check(
            "campaign_id is unique",
            campaigns["campaign_id"].is_unique,
        )
    )

    results.append(
        run_check(
            "campaign_event_id is unique",
            campaign_events["campaign_event_id"].is_unique,
        )
    )

    print("\n" + "-" * 65)
    print("2. NULL CHECKS")
    print("-" * 65)

    results.append(
        run_check(
            "customers has no null values",
            customers.isnull().sum().sum() == 0,
        )
    )

    results.append(
        run_check(
            "products has no null values",
            products.isnull().sum().sum() == 0,
        )
    )

    results.append(
        run_check(
            "transactions has no unexpected null values",
            transactions.drop(columns=["store_id"], errors="ignore")
            .isnull()
            .sum()
            .sum()
            == 0,
        )
    )

    results.append(
        run_check(
            "web_events has no null values",
            web_events.isnull().sum().sum() == 0,
        )
    )

    results.append(
        run_check(
            "campaigns has no null values",
            campaigns.isnull().sum().sum() == 0,
        )
    )

    results.append(
        run_check(
            "campaign_events has no null values",
            campaign_events.isnull().sum().sum() == 0,
        )
    )

    print("\n" + "-" * 65)
    print("3. FOREIGN KEY CHECKS")
    print("-" * 65)

    results.append(
        run_check(
            "all transaction customer_ids exist",
            transactions["customer_id"]
            .isin(customers["customer_id"])
            .all(),
        )
    )

    results.append(
        run_check(
            "all transaction product_ids exist",
            transactions["product_id"]
            .isin(products["product_id"])
            .all(),
        )
    )

    results.append(
        run_check(
            "all web-event customer_ids exist",
            web_events["customer_id"]
            .isin(customers["customer_id"])
            .all(),
        )
    )

    results.append(
        run_check(
            "all web-event product_ids exist",
            web_events["product_id"]
            .isin(products["product_id"])
            .all(),
        )
    )

    results.append(
        run_check(
            "all campaign-event customer_ids exist",
            campaign_events["customer_id"]
            .isin(customers["customer_id"])
            .all(),
        )
    )

    results.append(
        run_check(
            "all campaign-event product_ids exist",
            campaign_events["product_id"]
            .isin(products["product_id"])
            .all(),
        )
    )

    results.append(
        run_check(
            "all campaign-event campaign_ids exist",
            campaign_events["campaign_id"]
            .isin(campaigns["campaign_id"])
            .all(),
        )
    )

    print("\n" + "-" * 65)
    print("4. PRODUCT BUSINESS RULES")
    print("-" * 65)

    results.append(
        run_check(
            "all product prices are positive",
            (products["unit_price"] > 0).all(),
        )
    )

    results.append(
        run_check(
            "all product costs are non-negative",
            (products["unit_cost"] >= 0).all(),
        )
    )

    results.append(
        run_check(
            "product cost does not exceed selling price",
            (products["unit_cost"] <= products["unit_price"]).all(),
        )
    )

    print("\n" + "-" * 65)
    print("5. TRANSACTION BUSINESS RULES")
    print("-" * 65)

    results.append(
        run_check(
            "all transaction quantities are positive",
            (transactions["quantity"] > 0).all(),
        )
    )

    results.append(
        run_check(
            "all gross amounts are non-negative",
            (transactions["gross_amount"] >= 0).all(),
        )
    )

    results.append(
        run_check(
            "all net amounts are non-negative",
            (transactions["net_amount"] >= 0).all(),
        )
    )

    results.append(
        run_check(
            "gross amount is never below net amount",
            (transactions["gross_amount"] >= transactions["net_amount"]).all(),
        )
    )

    gross_check = (
        transactions["unit_price"] * transactions["quantity"]
    ).round(2)

    results.append(
        run_check(
            "gross_amount equals unit_price x quantity",
            (gross_check == transactions["gross_amount"].round(2)).all(),
        )
    )

    net_check = (
        transactions["gross_amount"]
        - transactions["discount_amount"]
    ).round(2)

    results.append(
        run_check(
            "net_amount equals gross minus discount",
            (net_check == transactions["net_amount"].round(2)).all(),
        )
    )

    profit_check = (
        transactions["net_amount"]
        - transactions["total_cost"]
    ).round(2)

    results.append(
        run_check(
            "profit equals net amount minus total cost",
            (profit_check == transactions["profit"].round(2)).all(),
        )
    )

    print("\n" + "-" * 65)
    print("6. WEB EVENT BUSINESS RULES")
    print("-" * 65)

    valid_web_events = {
        "page_view",
        "search",
        "product_view",
        "wishlist",
        "add_to_cart",
        "remove_from_cart",
        "checkout",
        "purchase",
    }

    results.append(
        run_check(
            "web event types are valid",
            web_events["event_type"]
            .isin(valid_web_events)
            .all(),
        )
    )

    valid_devices = {
        "Mobile",
        "Desktop",
        "Tablet",
    }

    results.append(
        run_check(
            "device types are valid",
            web_events["device_type"]
            .isin(valid_devices)
            .all(),
        )
    )

    print("\n" + "-" * 65)
    print("7. CAMPAIGN BUSINESS RULES")
    print("-" * 65)

    results.append(
        run_check(
            "all campaign budgets are positive",
            (campaigns["budget"] > 0).all(),
        )
    )

    results.append(
        run_check(
            "campaign end date is not before start date",
            (campaigns["end_date"] >= campaigns["start_date"]).all(),
        )
    )

    print("\n" + "-" * 65)
    print("8. CAMPAIGN EVENT BUSINESS RULES")
    print("-" * 65)

    valid_campaign_events = {
        "impression",
        "click",
        "conversion",
    }

    results.append(
        run_check(
            "campaign event types are valid",
            campaign_events["event_type"]
            .isin(valid_campaign_events)
            .all(),
        )
    )

    results.append(
        run_check(
            "campaign event revenue is non-negative",
            (campaign_events["revenue"] >= 0).all(),
        )
    )

    non_conversion_revenue = campaign_events.loc[
        campaign_events["event_type"] != "conversion",
        "revenue",
    ]

    results.append(
        run_check(
            "non-conversion events have zero revenue",
            (non_conversion_revenue == 0).all(),
        )
    )

    conversion_revenue = campaign_events.loc[
        campaign_events["event_type"] == "conversion",
        "revenue",
    ]

    results.append(
        run_check(
            "conversion events have positive revenue",
            (conversion_revenue > 0).all(),
        )
    )

    print("\n" + "-" * 65)
    print("9. TARGETING SIGNAL CHECKS")
    print("-" * 65)

    transaction_check = transactions.merge(
        customers[
            [
                "customer_id",
                "favorite_category",
            ]
        ],
        on="customer_id",
        how="left",
    )

    transaction_match_rate = (
        transaction_check["category"]
        == transaction_check["favorite_category"]
    ).mean()

    print(
        "Transaction favorite-category match rate:",
        f"{transaction_match_rate * 100:.2f}%",
    )

    results.append(
        run_check(
            "transaction targeting signal exceeds random baseline",
            transaction_match_rate > (1 / 7),
        )
    )

    web_check = web_events.merge(
        customers[
            [
                "customer_id",
                "favorite_category",
            ]
        ],
        on="customer_id",
        how="left",
    )

    web_match_rate = (
        web_check["category"]
        == web_check["favorite_category"]
    ).mean()

    print(
        "Web-event favorite-category match rate:",
        f"{web_match_rate * 100:.2f}%",
    )

    results.append(
        run_check(
            "web targeting signal exceeds random baseline",
            web_match_rate > (1 / 7),
        )
    )

    print("\n" + "=" * 65)

    passed = sum(results)
    total = len(results)
    failed = total - passed

    print(f"CHECKS PASSED: {passed}/{total}")
    print(f"CHECKS FAILED: {failed}/{total}")

    if failed == 0:
        print("\nPHASE 1 VALIDATION PASSED")
        print("All synthetic retail datasets are ready for GCP ingestion.")
    else:
        print("\nPHASE 1 VALIDATION FAILED")
        print("Fix the failed checks before moving to Phase 2.")
        raise AssertionError(
            f"{failed} validation check(s) failed."
        )

    print("=" * 65 + "\n")


if __name__ == "__main__":
    validate_all()cd ~/retail-media-platform
source .venv/bin/activate