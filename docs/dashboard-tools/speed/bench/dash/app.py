"""Dash page: the small table is loaded into memory at start, as the Dash docs do."""
import pandas as pd
import plotly.express as px
from dash import Dash, Input, Output, callback, dcc, html

WAREHOUSE = "postgresql+psycopg://postgres:bench@localhost:5439/postgres"
df = pd.read_sql("select event_date, month, dau, wau, mau from daily", WAREHOUSE)

app = Dash(compress=True)
app.layout = html.Div([
    dcc.Dropdown(sorted(df.month.unique(), reverse=True), "2026-06", id="month", clearable=False),
    html.P("Average DAU"),
    html.H1(id="kpi"),
    dcc.Graph(id="chart"),
])


@callback(Output("kpi", "children"), Output("chart", "figure"), Input("month", "value"))
def draw(month):
    some = df[df.month == month]
    return f"{some.dau.mean():,.0f}", px.line(some, x="event_date", y=["dau", "wau", "mau"])


server = app.server
