install.packages("remotes")
remotes::install_github("dutangc/CASdatasets")

library(CASdatasets)

data(package = "CASdatasets")

data(freMTPL2freq, package = "CASdatasets")
str(freMTPL2freq)


set.seed(123)  # reproducibility

n <- nrow(freMTPL2freq)

# Simulate policy inception dates spread across 3 years
freMTPL2freq$PolicyDate <- sample(
  seq(as.Date('2020-01-01'), as.Date('2022-12-31'), by = "day"),
  n, replace = TRUE
)



library(dplyr)
library(lubridate)

monthly_claims <- freMTPL2freq %>%
  mutate(month = floor_date(PolicyDate, "month")) %>%
  group_by(month) %>%
  summarise(
    ClaimNb = sum(ClaimNb),
    Exposure = sum(Exposure),
    Frequency = ClaimNb / Exposure   # claims per unit exposure — standard actuarial metric
  ) %>%
  rename(ds = month)



prophet_df <- monthly_claims %>%
  select(ds, y = Frequency)

head(prophet_df)


plot(prophet_df$ds, prophet_df$y, type = "l")


install.packages("prophet")
library(prophet)


m <- prophet(prophet_df)
future <- make_future_dataframe(m, periods = 6, freq = "month")
forecast <- predict(m, future)

plot(m, forecast)
prophet_plot_components(m, forecast)


library(prophet)
df.cv <- cross_validation(m, initial = 365, period = 90, horizon = 90, units = 'days')
df.p <- performance_metrics(df.cv)
print(df.p)


m_simple <- prophet(prophet_df, yearly.seasonality = FALSE)
df.cv2 <- cross_validation(m_simple, initial = 365, period = 90, horizon = 90, units = 'days')
df.p2 <- performance_metrics(df.cv2)
print(df.p2)