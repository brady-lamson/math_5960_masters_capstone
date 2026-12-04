== Model Diagnostics

=== Summary Diagnostics

@model_diagnostics shows the results from some basic convergence diagnostic checks for all four Bayesian models. All models were fit with the same settings, using 4 chains, $10,000$ iterations and $5,000$ warmup iterations. This gave each model $20,000$ post warmup draws. Summary diagnostics were taken across all model parameters, including model coefficients, variance parameters, and county-level random effects. The ICAR models also include parameters associated with the ICAR spatial effects. The maximums and minimums were chosen as worst-case scenario diagnostics. 

#include "../tables/model_diagnostics.typ"

Starting with the $hat(R)$ values, none exceed the typical guide of $1.01$. The full model gets the closest to this threshold however, landing at $1.008$. As for effective sample sizes, there appear to be large differences in sampling efficiency across models. The ICAR model in particular contains a far larger maximum effective sample size at the bulk. The full model, yet again, has the only value of concern. Its minimum bulk ESS is only 798, which could indicate, alongside its max $hat(R)$ value, that the chains need to be ran for longer to reach convergence. As for the intercept only and CDL models, they appear to have very similar results. 

=== Diagnostic Plots

#let sdcar = $hat(sigma)_("car")$

Various diagnostic plots were examined for all four Bayesian models using the `bayesplot` package on CRAN. For this report, only the plots from the full model are shown due to its poor diagnostic results. Starting with the trace plots in @mcmc_trace, there don't appear to be any extremely concerning trends to note. All 4 chains appear to explore the distributions for all 3 variables. The `bayesplot` package warns where there are any diverging chains and its output determined that there were none. It is worth pointing out that upon visual inspection, the intercept and `prop_corn_soy` trace plots do appear less dense than the #sdcar variable.

#figure(
  image("../../../images/mcmc_trace_full_model.png", width: 100%),
  caption: "Trace plots from MCMC Draws for the full model (ICAR and CDL covariate)."
) <mcmc_trace>

The autocorrelation plots in @mcmc_acf show large differences in sampling efficiency between the three variables. The #sdcar parameter shows a steep decline early on, indicating that dependence between successive MCMC draws diminishes quickly. Both the intercept and `prop_corn_soy` parameters show a gradual decline, which indicates more persistent autocorrelation and lower sampling efficiency for those parameters. 

#figure(
  image("../../../images/mcmc_acf_full_model.png", width: 100%),
  caption: "ACF plots from MCMC Draws for the full model (ICAR and CDL covariate)."
) <mcmc_acf>

The rank plots in @mcmc_rank check chain convergence by pooling all of the draws together and ranking them. Each histogram represents how the draws of a parameter within a given chain were ranked across all chains. Each parameter gets one histogram per chain. The ideal behavior is uniformity across the chains. The #sdcar parameter does not show perfect uniformity but it also does not exhibit any extremely problematic trends. The intercept and `prop_corn_soy` parameters, meanwhile, do show concerning behavior. In chains two and four, the rank histograms for the two parameters are almost perfect opposites of one another. This is consistent with the strong negative posterior correlation observed between the parameters in @mcmc_pairs, suggesting substantial dependence in their posterior distributions. Additionally, the pronounced peaks and valleys near the extremes of the rank distributions suggest that these chains are not contributing evenly across the pooled posterior draws. This warrants some caution when interpreting the individual regression coefficients.

#figure(
  image("../../../images/mcmc_rank_full_model.png"),
    caption: "Rank histograms from MCMC Draws for the full model (ICAR and CDL covariate)."
) <mcmc_rank>

#let sdcar = $hat(sigma)_("car")$

As for the collection of plots in @mcmc_pairs, there are some interesting results. For reference, the left diagonal set of plots show the posterior histograms of each variable. The scatter plots surrounding the #sdcar parameter show its relationship to the other two parameters. The outermost scatter plots show the relationship between the `prop_corn_soy` parameter and the intercept. The scatter plots are the most interesting to interpret. The ones surrounding #sdcar indicate no apparently collinearity with the intercept or prop corn soy parameters. The top right and bottom left plots, however, show an almost perfect negative collinearity between the intercept and `prop_corn_soy` parameters. This is concerning, as it appears to indicate that the two parameters are essentially sharing information and that `prop_corn_soy` is acting as a part of the intercept. 

#figure(
  image("../../../images/mcmc_pairs_full_model.png", width: 80%),
  caption: "Variable plots from MCMC Draws for the full model (ICAR and CDL covariate)."
) <mcmc_pairs>

These relationships are consistent across the various models. The ICAR model shows the same scattering as shown in the plots surrounding #sdcar, and the CDL model shows the same extreme negative collinearity between variables. 
