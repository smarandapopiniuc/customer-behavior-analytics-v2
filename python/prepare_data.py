import pandas as pd
import numpy as np
import os

# ============================================================
# CONFIG
# ============================================================
INPUT_FILE      = r"data\FactEvents.csv"
OUTPUT_PURCHASES = r"data\fact_purchases.csv"
OUTPUT_EVENTS    = r"data\fact_events.csv"

# ============================================================
# LOAD
# ============================================================
print("Loading FactEvents...")
df = pd.read_csv(INPUT_FILE, low_memory=False)
print(f"  Rows loaded: {len(df):,}")
print(f"  Columns: {list(df.columns)}")
print(f"  Stage_Clean distinct values: {df['Stage_Clean'].unique()}")

# ============================================================
# CLEAN
# ============================================================

# client_id — use the already-cleaned integer column
df['client_id'] = pd.to_numeric(df['ClientID_Clean'], errors='coerce').astype('Int64')

# sku — strip quotes, convert to integer (null for events with no product)
df['sku_clean'] = (
    df['sku']
    .astype(str)
    .str.strip()
    .str.replace('"', '', regex=False)
    .replace('', np.nan)
)
df['sku_clean'] = pd.to_numeric(df['sku_clean'], errors='coerce').astype('Int64')

# timestamp — parse to datetime
df['timestamp'] = pd.to_datetime(df['timestamp'], errors='coerce')

# date_key — YYYYMMDD integer for FK to dim_date
df['date_key'] = df['timestamp'].dt.strftime('%Y%m%d').astype('Int64')

# drop rows with no client or no timestamp
df = df.dropna(subset=['client_id', 'timestamp'])
print(f"  Rows after cleaning: {len(df):,}")

# ============================================================
# SPLIT: fact_purchases vs fact_events
# ============================================================
mask_purchase = df['Stage_Clean'] == 'Purchase'

fact_purchases = df[mask_purchase][['client_id', 'sku_clean', 'date_key', 'timestamp']].copy()
fact_purchases.rename(columns={'sku_clean': 'sku'}, inplace=True)
fact_purchases['quantity'] = 1
fact_purchases['revenue']  = np.nan
fact_purchases.insert(0, 'purchase_id', range(1, len(fact_purchases) + 1))

fact_events = df[~mask_purchase][['client_id', 'sku_clean', 'date_key', 'timestamp', 'Stage_Clean']].copy()
fact_events.rename(columns={'sku_clean': 'sku', 'Stage_Clean': 'event_type'}, inplace=True)
fact_events.insert(0, 'event_id', range(1, len(fact_events) + 1))

print(f"\nfact_purchases rows: {len(fact_purchases):,}")
print(f"fact_events rows:    {len(fact_events):,}")
print(f"fact_events types:\n{fact_events['event_type'].value_counts()}")

# ============================================================
# EXPORT
# ============================================================
os.makedirs('data', exist_ok=True)

fact_purchases.to_csv(OUTPUT_PURCHASES, index=False)
fact_events.to_csv(OUTPUT_EVENTS, index=False)

print("\nDone. Files written:")
print(f"  {OUTPUT_PURCHASES}")
print(f"  {OUTPUT_EVENTS}")
