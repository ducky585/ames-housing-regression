# Regression Analysis of Housing Prices

A multiple linear regression study of housing prices in Ames, Iowa, covering model selection, interaction effects, inference, and full diagnostic validation in R.

**Course:** Statistical Modelling I (MDA9159A), Master of Data Analytics, Western University
**Author:** Waleed Chaudhry

## Overview

Models the log of sale price for 1,460 residential homes (from the Kaggle *House Prices: Advanced Regression Techniques* dataset, 81 variables) as a function of structural and locational predictors: overall quality, living area, garage, basement, year built, and neighborhood.

## Results

| Metric | Value |
|---|---|
| Adjusted R² | **0.834** |
| Test-set RMSE | **$29,754** |

- **Overall Quality** and **Above-Ground Living Area** are the strongest price drivers, alongside significant neighborhood effects (e.g., NoRidge, NridgHt, StoneBr).
- A significant **negative Quality × Living Area interaction** reveals diminishing returns on size for high-quality homes — extra square footage adds less value in luxury properties.
- 95% confidence intervals confirm the positive effect of quality (CI: 0.118–0.161, excluding zero).

## Method

1. Log-transform right-skewed sale prices; 70/30 train/test split
2. Fit baseline multiple linear regression, then add a Quality × Area interaction term
3. Refine with stepwise selection (AIC)
4. Validate: residual and Q-Q plots, Scale-Location, VIF (< 2.5 for all continuous predictors), Cook's distance (no influential outliers)
5. Evaluate on the held-out test set

## Repository Contents

- `house_prices_regression.R` — full analysis pipeline
- `report.pdf` — complete write-up with figures and interpretation

## Running

Requires R with `tidyverse`, `skimr`, `GGally`, `car`, `MASS`, `broom` (the script installs missing packages automatically). Download `train.csv` from the [Kaggle competition](https://www.kaggle.com/c/house-prices-advanced-regression-techniques/data) into the project directory, then:

```r
source("house_prices_regression.R")
```
