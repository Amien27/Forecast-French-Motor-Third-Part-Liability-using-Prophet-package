data(package = "CASdatasets")

data(freMTPL2freq, package = "CASdatasets")
str(freMTPL2freq)

library(dplyr)
library(ggplot2)
library(MASS)

# Distribution of claim counts (sanity check)
table(freMTPL2freq$ClaimNb)

# Claim frequency by driver age bucket
freMTPL2freq %>%
  mutate(age_bucket = cut(DrivAge, breaks = c(18,25,35,45,55,65,100))) %>%
  group_by(age_bucket) %>%
  summarise(freq = sum(ClaimNb)/sum(Exposure)) %>%
  ggplot(aes(age_bucket, freq)) + 
  geom_col(fill = "steelblue") +
  labs(title = "Claim Frequency by Driver Age Group",
       x = "Driver Age Group", y = "Claims per Unit Exposure") +
  theme_minimal()



freMTPL2freq %>%
  mutate(bm_bucket = cut(BonusMalus, breaks = c(50,60,70,80,100,150,250))) %>%
  group_by(bm_bucket) %>%
  summarise(freq = sum(ClaimNb)/sum(Exposure)) %>%
  ggplot(aes(bm_bucket, freq)) + 
  geom_col(fill = "darkorange") +
  labs(title = "Claim Frequency by Bonus-Malus Level",
       x = "Bonus-Malus Score", y = "Claims per Unit Exposure") +
  theme_minimal()

set.seed(123)
sample_data <- freMTPL2freq[sample(nrow(freMTPL2freq), 100000), ]

glm_model_simple <- glm(
  ClaimNb ~ VehPower + VehAge + DrivAge + BonusMalus + 
    offset(log(Exposure)),
  family = poisson(link = "log"),
  data = sample_data
)
summary(glm_model_simple)


dispersion <- sum(residuals(glm_model_simple, type = "pearson")^2) / glm_model_simple$df.residual
dispersion


library(MASS)

glm_nb_simple <- glm.nb(
  ClaimNb ~ VehPower + VehAge + DrivAge + BonusMalus + 
    offset(log(Exposure)),
  data = sample_data
)
summary(glm_nb_simple)


dispersion <- sum(residuals(glm_nb_simple, type = "pearson")^2) / glm_nb_simple$df.residual
dispersion




# Save the NB model object (so it can be reloaded later without refitting)
saveRDS(glm_nb_simple, "glm_nb_model.rds")

# Save readable text summaries
capture.output(summary(glm_model), file = "glm_poisson_summary.txt")
capture.output(summary(glm_nb_simple), file = "glm_nb_summary.txt")


model_comparison <- data.frame(
  Model = c("Poisson", "Negative Binomial"),
  AIC = c(AIC(glm_model), AIC(glm_nb_simple)),
  Dispersion_or_Theta = c(1.963779, 0.842)  # your computed dispersion, and NB's theta
)

write.csv(model_comparison, "glm_model_comparison.csv", row.names = FALSE)









library(dplyr)
library(ggplot2)
png("claim_freq_by_age.png", width = 800, height = 500)
print(
  freMTPL2freq %>%
    mutate(age_bucket = cut(DrivAge, breaks = c(18,25,35,45,55,65,100))) %>%
    group_by(age_bucket) %>%
    summarise(freq = sum(ClaimNb)/sum(Exposure)) %>%
    ggplot(aes(age_bucket, freq)) + 
    geom_col(fill = "steelblue") +
    labs(title = "Claim Frequency by Driver Age Group",
         x = "Driver Age Group", y = "Claims per Unit Exposure") +
    theme_minimal()
)
dev.off()

png("claim_freq_by_bonusmalus.png", width = 800, height = 500)
print(
  freMTPL2freq %>%
    mutate(bm_bucket = cut(BonusMalus, breaks = c(50,60,70,80,100,150,250))) %>%
    group_by(bm_bucket) %>%
    summarise(freq = sum(ClaimNb)/sum(Exposure)) %>%
    ggplot(aes(bm_bucket, freq)) + 
    geom_col(fill = "darkorange") +
    labs(title = "Claim Frequency by Bonus-Malus Level",
         x = "Bonus-Malus Score", y = "Claims per Unit Exposure") +
    theme_minimal()
)
dev.off()





write.csv(sample_data, "glm_sample_data.csv", row.names = FALSE)

