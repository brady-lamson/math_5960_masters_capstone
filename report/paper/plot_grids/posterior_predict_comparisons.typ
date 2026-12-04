#figure(
  grid(
    columns: 2,
    [#image("../../../images/epred_vs_linpred_estimates.png")],
    [#image("../../../images/epred_vs_predict_estimates.png")],
    [#image("../../../images/epred_vs_linpred_sd.png")],
    [#image("../../../images/epred_vs_predict_sd.png")],
  ),
  caption: "Plots comparing the county estimates and standard deviations from different posterior prediction functions. The functions compared are `posterior_epred()`, `posterior_linpred()` and `posterior_predict()`. The draws were taken from the spatial random effects (ICAR) model."
) <posterior_predict_comparisons>
