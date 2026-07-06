import numpy as np
import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.exc import OperationalError


df = pd.read_csv(r"C:\Users\verma\Downloads\uber_india_trips.csv")

print(df.head())

print(df.info())

print(df.shape)

print(df.describe())

print(df.isnull().sum())

df["driver_rating"] = df["driver_rating"].fillna(df["driver_rating"].mean())

df["rider_rating"] = df["rider_rating"].fillna(df["rider_rating"].mean())

print(df.isnull().sum())

print(df.duplicated().sum())

print(df.columns)

df["fare_per_km"] = round(df["fare_inr"] / df["distance_km"].replace(0, np.nan), 2)
df["fare_per_km"] = df["fare_per_km"].replace([np.inf, -np.inf], np.nan).fillna(0)

df["peak_hour"] = np.where(
  (df["trip_hour"]>8) & (df["trip_hour"]<=11) |
  (df["trip_hour"]>17) & (df["trip_hour"]<=21),"Peak","Non-Peak"
)

df["is_weekend"] = np.where(
  (df["day_of_week"]).isin(["Saturday","Sunday"]),"Yes","No"
)

print(df)

city_revenue = df.groupby("city")["fare_inr"].sum().sort_values(ascending=False)
print(city_revenue)

popular_ride_type = df["ride_type"].value_counts()
print(popular_ride_type)

most_used_payment_method = df["payment_method"].value_counts()
print(most_used_payment_method)

avg_driver_rating = round(df["driver_rating"].mean(),2)
print(avg_driver_rating)

avg_distance = round(df["distance_km"].mean(),2)
print(avg_distance)

most_revenue_week = df.groupby("day_of_week")["fare_inr"].sum().sort_values(ascending=False)
print(most_revenue_week)

avg_waiting_time = round(df["wait_time_min"].mean(),2)
print(f"The Waiting Time in Min Is :", avg_waiting_time)

trip_duration = round(df["trip_duration_min"].mean(),2)
print(f"The Trip Duration In Min Is:", trip_duration)



try:
    engine = create_engine(
        "mysql+pymysql://root:Bhavek22%40@127.0.0.1:3306/uber_project"
    )
    # Test connection first
    with engine.connect() as conn:
        print("✅ Connection Successful!")

    # Upload DataFrame to SQL
    df.to_sql(
        name="uber_trips",
        con=engine,
        if_exists="replace",
        index=False
    )
    print("✅ Data Uploaded Successfully to MySQL!")

    # Verify
    result = pd.read_sql("SELECT * FROM uber_trips LIMIT 5", engine)
    print(result)

except OperationalError as e:
    print("❌ Connection Failed!")
    print("Error:", e)