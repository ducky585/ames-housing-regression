# ============================================================
# Regression Analysis of Housing Prices (Ames, Iowa)
# MDA9159A - Statistical Modelling I, Western University
# Author: Waleed Chaudhry
# ============================================================

## 0. Setup ---------------------------------------------------
packages <- c("tidyverse", "skimr", "GGally", "car", "MASS", "broom")
new <- packages[!(packages %in% installed.packages()[, "Package"])]
if (length(new)) install.packages(new)
lapply(packages, library, character.only = TRUE)

# Ensure tidyverse functions take priority
select <- dplyr::select
filter <- dplyr::filter

## 1. Load data -----------------------------------------------
hp <- read.csv("train.csv", stringsAsFactors = FALSE)

vars <- c("SalePrice", "OverallQual", "GrLivArea", "GarageCars",
          "GarageArea", "TotalBsmtSF", "YearBuilt", "Neighborhood")
hp <- hp[, vars]
hp <- na.omit(hp)

hp$Neighborhood <- as.factor(hp$Neighborhood)
hp$LogSalePrice <- log(hp$SalePrice)

## 2. Summary Statistics --------------------------------------
print("--- SUMMARY STATISTICS ---")
hp %>%
  select(SalePrice, OverallQual, GrLivArea, GarageArea,
         TotalBsmtSF, YearBuilt) %>%
  skim()

## 3. Exploratory plots ---------------------------------------
hist(hp$SalePrice, breaks = 30, main = "Sale Price Distribution",
     col = "lightblue", xlab = "SalePrice")

ggplot(hp, aes(x = factor(OverallQual), y = SalePrice)) +
  geom_boxplot(fill = "lightblue") +
  labs(title = "Sale Price by Overall Quality",
       x = "Overall Quality", y = "Sale Price")

ggplot(hp, aes(x = GrLivArea, y = SalePrice)) +
  geom_point(alpha = 0.6, color = "darkblue") +
  labs(title = "Sale Price vs Living Area",
       x = "Above-Ground Living Area (sq ft)", y = "Sale Price")

## 4. Train/Test split ----------------------------------------
set.seed(123)
n <- nrow(hp)
train_idx <- sample(1:n, size = floor(0.7 * n))
train <- hp[train_idx, ]
test  <- hp[-train_idx, ]

## 5. Baseline model ------------------------------------------
m1 <- lm(LogSalePrice ~ OverallQual + GrLivArea + GarageCars +
           GarageArea + TotalBsmtSF + YearBuilt + Neighborhood,
         data = train)
summary(m1)
vif(m1)

## 6. Interaction + Stepwise model -----------------------------
m2 <- lm(LogSalePrice ~ OverallQual * GrLivArea + GarageCars +
           GarageArea + TotalBsmtSF + YearBuilt + Neighborhood,
         data = train)

m_step <- stepAIC(m2, direction = "both", trace = FALSE)
summary(m_step)

## 7. Confidence Intervals -------------------------------------
print("--- 95% CONFIDENCE INTERVALS ---")
confint(m_step, level = 0.95)

## 8. Diagnostics ---------------------------------------------
par(mfrow = c(2, 2))
plot(m_step)
par(mfrow = c(1, 1))

ggplot(data.frame(fitted = fitted(m_step),
                  resid  = resid(m_step)),
       aes(x = fitted, y = resid)) +
  geom_point(alpha = 0.6) +
  geom_hline(yintercept = 0, color = "red") +
  labs(title = "Residuals vs Fitted", x = "Fitted Values", y = "Residuals")

## 9. Predict & performance -----------------------------------
test$pred_log   <- predict(m_step, newdata = test)
test$pred_price <- exp(test$pred_log)

rmse <- sqrt(mean((test$SalePrice - test$pred_price)^2))
print(paste("Test RMSE:", round(rmse, 2)))

## 10. Save key outputs ----------------------------------------
sink("model_summary.txt")
summary(m_step)
cat("\nTest RMSE:", rmse)
sink()

write.csv(test, "predictions.csv", row.names = FALSE)
cat("Project pipeline complete! Check 'model_summary.txt' and 'predictions.csv'.\n")
