import pandas as pd

# Read your CSV
df = pd.read_csv("order_products_prior.csv")

# Randomly sample rows
df_sampled = df.sample(n=50000, random_state=42)  # set random_state for reproducibility

# Save the result
df_sampled.to_csv("order_products_prior_sampled.csv", index=False)
