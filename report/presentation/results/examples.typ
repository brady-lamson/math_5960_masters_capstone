#let acs_est = $hat(theta)^("acs")$
#let acs_var = $hat(sigma^2)^("acs")$
#let fh_est = $hat(theta)^("FH")$
#let gamma_est = $hat(gamma)$

== Example Calculations - Frequentist (i)

#align(horizon)[
  #set text(size: 10pt)

  / Formula (intercept only):
    $
      #fh_est &= #gamma_est dot #acs_est + (1 - #gamma_est) dot hat(beta_0)
    $

  / Components (Grundy County):

    $
      hat(beta_0) &= -2.055 quad sigma^2 &= 0.182 \
      #acs_est &= -2.502 quad #acs_var &= 0.024 
    $

  / Shrinkage Value $gamma$:

    $
      #gamma_est &= sigma^2 / (sigma^2 + #acs_var) \
      &= 0.182 / (0.182 + 0.024) \
      &approx 0.883
    $
]

== Example Calculations - Frequentist (ii)

#align(horizon)[
  #set text(size: 9pt)

  / Calculation:

    $
      #fh_est &= #gamma_est dot #acs_est + (1 - #gamma_est) dot hat(beta_0) \
      &= (0.883 dot -2.502) + (0.117 dot -2.055) \
      &approx -2.450
    $

  / Predicted Vacancy Rate:

    $
      1 / (1 + e^(-x)) = 1 / (1 + e^(2.45)) approx 0.0749,
    $

    Fay-Herriot Estimate: $7.49%$ vacancy rate. 
    
    Direct Estimate: $7.57%$ vacancy rate.

  #text(size: 8pt)[
    - Values match those provided by `emdi` for this county.
  ]
]

== Example Calculations - Bayesian
#align(horizon)[
  #set text(size: 10pt)

  / Formula:
    $
      #fh_est &= hat(beta_0) + (sigma_("random effect") dot z["Grundy"])
    $

  / Components:
    $
      &"Intercept Only" quad &"Spatial Effects"\
      &hat(beta_0) = -2.06 quad &hat(beta_0) = -2.05 \
      &sigma_("RE") = 0.43 quad &sigma_("ICAR") = 0.90 \
      &z = -0.91 quad &z = -0.44
    $
  
  / Results:
    $
      #fh_est _("Intercept") = -2.45, quad #fh_est _("ICAR") = -2.44
    $
]
