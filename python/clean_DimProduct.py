import pandas as pd
df = pd.read_csv(r"data\DimProduct.csv")
df['sku'] = df['sku'].astype(str).str.replace('"', '').str.strip().astype(int)
df['category'] = df['category'].astype(str).str.replace('"', '').str.strip()
df.to_csv(r"data\dim_product.csv", index=False)
print(df.head())
print(f"Rows: {len(df):,}")