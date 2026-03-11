import pandas as pd
import numpy as np

# Load clean client list from your existing pipeline output
datafile = pd.read_csv(r"data\FactEvents.csv")
clients = datafile[['ClientID_Clean']].drop_duplicates().reset_index(drop=True)
clients.rename(columns={'ClientID_Clean': 'client_id'}, inplace=True)
n = len(clients)

# Gender — realistic slight skew
clients['gender'] = np.random.choice(
    ['Female', 'Male'],
    size=n,
    p=[0.54, 0.46]
)

# Age — skewed toward 25-45 (core online shoppers)
ages = np.random.lognormal(mean=3.55, sigma=0.3, size=n)
ages = np.clip(ages, 18, 75)
clients['age'] = ages.round().astype(int)

# Country — weighted toward BE/FR as primary markets
clients['country'] = np.random.choice(
    ['BE', 'FR', 'NL', 'DE', 'IT'],
    size=n,
    p=[0.35, 0.28, 0.18, 0.12, 0.07]
)

# RFM segment — realistic e-commerce distribution
clients['segment'] = np.random.choice(
    ['Champions', 'Loyal', 'At Risk', 'Lost', 'New'],
    size=n,
    p=[0.10, 0.20, 0.25, 0.30, 0.15]
)

clients.to_csv(r"data\dim_client.csv", index=False)
print(clients.head())
print(clients['segment'].value_counts())
print(clients['country'].value_counts())