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