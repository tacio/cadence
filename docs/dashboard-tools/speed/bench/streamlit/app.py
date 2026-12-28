"""Streamlit page: the small table is cached in memory with st.cache_data, as the Streamlit docs do."""
import pandas as pd
import streamlit as st

WAREHOUSE = "postgresql+psycopg://postgres:bench@localhost:5439/postgres"


@st.cache_data(ttl=3600)
def load():
    return pd.read_sql("select event_date, month, dau, wau, mau from daily", WAREHOUSE)


df = load()
month = st.selectbox("Month", sorted(df.month.unique(), reverse=True))
some = df[df.month == month]
st.metric("Average DAU", f"{some.dau.mean():,.0f}")
st.line_chart(some, x="event_date", y=["dau", "wau", "mau"])
