# This script exists to compare the three key posterior_predict type
# functions present in brms. For this project, epred and linpred
# SHOULD be identical, whereas epred should be nearly identical for
# the estimates, but have far higher standard deviations due to also
# taking into account the known survey variance from the acs

library(brms)
library(dplyr)
library(sf)
library(readr)
library(posterior)
library(ggplot2)
source("src/R/collect_metrics.R")
source("src/R/transformations.R")
source("src/R/plotting.R")

# LOAD MODELS ---
folder <- "models"
fit = readRDS(paste0(folder, "/icar_only.rds"))

preds <- brms::posterior_predict(fit) %>% inv_logit()
epred <- brms::posterior_epred(fit) %>% inv_logit()
linpred <- brms::posterior_linpred(fit) %>% inv_logit()

mu_preds <- colMeans(preds)
mu_epred <- colMeans(epred)
mu_linpred <- colMeans(linpred)

sd_preds <- apply(preds, 2, sd)
sd_epred <- apply(epred, 2, sd)
sd_linpred <- apply(linpred, 2, sd)

# Grundy draws
gpreds <- preds[, 1] %>% tibble(value=.) %>% mutate(method="predict")
gepred <- epred[, 1] %>% tibble(value=.) %>% mutate(method="epred")
glinpred <- linpred[, 1] %>% tibble(value=.) %>% mutate(method="linpred")
draw_df <- dplyr::bind_rows(gpreds, gepred, glinpred)

ggplot(draw_df, aes(x = value, color = method, fill = method)) +
    geom_density(
        aes(linetype = method),
        alpha = 0.2,
        linewidth = 1
    ) +
    scale_linetype_manual(values = c(
        predict = "solid",
        epred = "dashed",
        linpred = "dotdash"
    )) +
    labs(
        title = "Posterior Draws for Grundy County",
        x = "Vacancy Rate",
        y = "Density",
        color = "Method",
        fill = "Method",
        linetype = "Method"
    ) +
    theme_minimal()

ggsave("images/posterior_prediction_function_comparisons.png")


# 4 scatterplots
basic_scatterplot(
    columnA=mu_epred, 
    columnB=mu_linpred, 
    columnA_name="epred", 
    columnB_name="linpred",
    title="Comparing Posterior Method Estimates - epred vs linpred", 
    abline=TRUE,
    color_by_abline = TRUE,
    legend=TRUE
)
ggsave("images/epred_vs_linpred_estimates.png")

basic_scatterplot(
    columnA=mu_epred, 
    columnB=mu_preds, 
    columnA_name="epred", 
    columnB_name="predict",
    title="Comparing Posterior Method Estimates - epred vs predict", 
    abline=TRUE,
    color_by_abline = TRUE,
    legend=TRUE
)
ggsave("images/epred_vs_predict_estimates.png")

basic_scatterplot(
    columnA=sd_epred, 
    columnB=sd_linpred, 
    columnA_name="epred", 
    columnB_name="linpred",
    title="Comparing Posterior Method Standard Deviations - epred vs linpred", 
    abline=TRUE,
    color_by_abline = TRUE,
    legend=TRUE
)
ggsave("images/epred_vs_linpred_sd.png")

basic_scatterplot(
    columnA=sd_epred, 
    columnB=sd_preds, 
    columnA_name="epred", 
    columnB_name="predict",
    title="Comparing Posterior Method Standard Deviations - epred vs predict", 
    abline=TRUE,
    color_by_abline = TRUE,
    match_limits = TRUE,
    legend=TRUE
)
ggsave("images/epred_vs_predict_sd.png")
