# beginning

Hello everyone, I'm honored to have you all here today. It's crazy to be here doing this right now. End of an era. Anyway, my name is Brady Lamson. My masters project is about small area estimation from a Bayesian perspective. We have a lot to cover today so let's get started.

# Intro

## Background 1

First, some background. 

American Community Survey results provided by the U.S. Census Bureau have long provided important estimates on various social, economic, housing and demographic topics across the entire country. While these estimates are often reliable for larger areas like at the state level, estimates of characteristics from smaller areas are often unreliable due to a smaller available sample size and higher sampling variance. This becomes an issue when examining direct survey estimates from sparsely populated areas at the county and census tract level.

## Background 2

One modeling solution for this was proposed by Fay and Herriot in 1979 @FayHerriot1979. This solution involved the model having the capability to "borrow information" from other areas in the overall domain, taking advantage of the known measurement error from the Bureau's direct survey estimates. This is alongside the ability to optionally include auxiliary covariates that can help model the characteristic being estimated. These auxiliary covariates could come from other survey results, or any other dataset that could be of use. This model is essentially an extension of a linear regression. We fit a new estimate, and adjust the original estimate based on its variance relative to the overall random effects. Precise estimates barely change, while less reliable ones see more adjustment. 

## Motivation

It has an issue though. It assumes the random effects are independent of one another. This often isn't the case, and alternatives solutions are needed when the characteristic of interest exhibits spatial autocorrelation. In other words, it is common that a characteristic of a given county, like median income, is more similar to other nearby counties than ones further away. The solution comes from models that use spatial random effects. Ones that take advantage of the spatial relationship between counties. Such as this borrowing of information only being possible for adjacent counties.

## Project Goal

This project uses a hierarchical Bayesian approach with spatial random effects and includes auxiliary information from the 2020 NASS Crop Data Layer. This is done to see if this approach can improve the 5-year (2016-2020) American Community Survey estimates for housing vacancy rates at the county level in Iowa. For model evaluation, the 2020 decennial census is used as the evaluation reference for housing vacancy rates. Five models will be examined in this project. Four use Bayesian methodologies and one uses a Frequentist method as a reference to ensure correct implementation of the other models.

## Overview

This is the order we'll be working through this project.

We'll first cover the motivating data, necessary processing and analysis. Then we'll cover the technical methodology used for modeling, followed by a breakdown of the results and a final discussion of limitations and overall conclusions. 





-------------------------------------------





# Data

## Sources overview

This project takes from three data sources overall. First, the 2020 decennial census, our source of truth. Second, the 2016-2020 5-year ACS estimates, our direct estimates. And finally, the 2020 USDA NASS crop data layer, our auxiliary covariate. 

## 2020 decennial census

Starting with the census. For anyone unfamiliar, it's an official process mandated by the constitution of the united states that is carried out every 10 year by the U.S. census bureau. It has the goal of determining the number of people living in the country. It is the official source of demographic and housing information, and, as such, is our source of truth. All model vacancy rate estimates will be compared to the values from the census. 

It's worth noting that the census isn't perfect, especially not the 2020 one. It's a human process with its own error, but examination of that error is well outside the scope of this project. More information on that can be found in the report. 

## ACS 1

The second and primary source of data for this project comes from the American Community Survey, otherwise known as the ACS. The ACS is an ongoing survey performed by the U.S. Census Bureau about the population of the country. The Census Bureau is primarily known for the Decennial Census, but the lesser-known ACS serves as a crucial companion piece to it. Instead of every 10 years, the ACS is sent out to a sample of addresses every single month of every single year @acsVsCensus. The ACS in this aspect fills a very important role, as it is able to provide current information between decennial census collections, and is also able to cover a more robust set of topics than the census. The tradeoff is that the ACS comes from a sample of households, so every result contains an additional degree of uncertainty. This "margin of error" is provided alongside every estimate and is key for how the fay-herriot model works. 

## ACS 2

The data from the ACS comes in two primary forms, 1-year and 5-year estimates. The 1-year estimates are less precise but more current, encompassing 12 months of collected data but only providing information on areas with a population size of at least $65,000$ @acsYearVersions. The 5-year estimates are based on 5 years of collected data, and so are more precise but less current. The 5-year estimates also provide information on all areas surveyed, so this even includes sparsely populated county or census tract level data @acsYearVersions. 

This project will be using the 2020 5-year estimates, encompassing survey data from 2016-2020 for each county in Iowa. The variables used correspond to the number of total housing units and vacant housing units. The ratio of the two is used to calculate a vacancy rate for each county in Iowa which functions as the response for this project. 

## CDL 1

The third source of data for this project is known as the Crop Data Layer, or CDL. According to the USGS, the CDL, created by the USDA National Agricultural Statistics Service (NASS), is "an annual raster, geo-referenced, crop-specific land cover data layer produced using satellite imagery and extensive agricultural ground reference data" @cdlUSGS. This goes back to 2008, and we're using the 2020 one for this project. 

This dataset contains per-pixel cropland classifications at a 30-meter resolution for the entire country. These classifications are used to calculate crop land coverage for each county in Iowa, the auxiliary covariate for the model. The full file for this is over 3GB, so careful processing is needed to work with it properly. 

## CDL 2

Here is a visual of the CDL from 2018. All the different colors on this map correspond to different crops. Particular attention should be given to the midwest, it has an enormous amount of crop coverage. 

## CDL 3

Zooming into Iowa, and we get a lot more information. This is from the 2010 CDL, sourced from databasin. You can see a snippet of the legend on the right. There are two big takeaways here we'll get into more later. First, Iowa is covered in crops. Second, it's almost entirely 2 crops. Corn and soybeans. 

# Data processing

## ACS processing steps

Before we talk more about that we have to cover the steps needed to get our data ready. Starting with the ACS and Census here. For the census all we gotta do is pull the two variables we need and calculate the vacancy rate.

For the acs? I thought transforming this data would be easy, but the errors mean there's a lot going on. We need to convert the margin of error to standard error, get the rate and its standard error, logit transform the rate and then adjust the standard error again. I'll explain all that in a second. 

The table here shows a snippet of the final result. One row per county. The geometry is here but empty just to show that it exists, really. 

## Raw variables and vacancy rates

The table shows the two variables needed to calculate the vacancy rate. The codes are for reference, really. It's what I pulled from the census api. 

The rate is as simple as you'd think. It's vacant units over total units per county. 

## Vacancy rate standard error

The U.S. census bureau has published guidelines on how to interact with the margin of error for an estimate. Converting it to a standard error is a simple division by a scalar. That scalar being the two sided 90% standard normal critical value.  

The rate error is taken from this formula. This formula only applies when A is a subset of B, so only proportions. So A here is our vacant units, B is our total units. It sounds obvious, but its worth pointing out that the uncertainty in the proportion comes from the uncertainty of both parts it. This will be important later. 

## Logit transformation

I mentioned a logit transformation earlier, why is that necessary? Well, it's cause the FH model is a linear regression at its core. So we have to abide by linear regression limitations such as its output encompassing the whole real line. A proportion is stuck in [0, 1]. So the logit transformation maps from that to the real line. 

## Standard error of logit

So a logit transformation is simple enough, but what about the error? You can't just naively pass that through the same transformation. It doesn't work. Thankfully we have the delta method to understand how certain transformations affect the variance of a random variable. The definition on screen is taken from Casela and Berger. 

The full derivation can be found in the report, but here it is. So this is the standard error of the logit of the vacancy rate. 

## full cdl overview

So the CDL. I mentioned it was pretty big. It has a rectangular dimension of 96 thousand by 154 thousand. That's almost 15 billion pixels. Granted, this includes pixels outside the US borders. Only about 9 billion are categorized. The point of me mentioning this is that naive processing is a bad idea. I crashed rstudio multiple times learning how to work with this. Remember, the goal here is to get crop land coverage per county in Iowa. So first we need to get down to just Iowa, then we need to work at the county level to get our covariate. 

For this first part, here are the steps I did. I had to get the TIGER shapefiles for Iowa from the census, and align the spatial projection of the CDL and the iowa shapefile. From there, I perform cropping and masking on the CDL using the iowa shapefile. Cropping narrows us down to the rectangular region containing Iowa, Masking makes all of the pixels outside Iowas borders NA. This gives us the Iowa CDL. 

All of this was done using the tigris and terra packages. I highly recommend them. tigris gets tiger shapefiles from the census api, and terra is a modern take on the base R Raster package. Swapping from raster to terra removed a lot of the friction i was initially running into. 

## Iowa cdl and covariate

The Iowa CDL is way smaller and easier to work with. It's about 1% of the size. To get the crop land coverage for each county, we do the same song and dance as last time... but at the county level. So we pull the COUNTY shapefiles, then iteratively crop and mask across the counties to calculate this proportion. Thankfully this object is a lot smaller, so this process doesn't take too long. 

It's very important to be careful of this step. Failing to do the masking for instance means you're counting pixels outside of the county borders and its hard to catch. For a couple months I was incorrectly taking the total as the size of the rectangular region without realizing it. 

The table is a snippet of the output. I keep corn and soybeans separate as reference. I'll justify why I include only those crops later in the presentation. What you may notice is how large these percentages are. This isn't a mistake, Iowa just has extreme levels of crop coverage. 





-------------------------------------------





# Data analysis

## spatial structure

This slide shows the spatial structure of Iowa. I chose this state for a reason. When working with county level data spatially it's extremely important how the counties are laid out. Some states have bizarre shapes and counties that are disjointed from the rest of the map, meaning they have no adjacent neighbors. Some, like Louisiana, have counties that are split in two, where the county exists as two areas that are not physically connected. This can cause problems and complexity that is out of scope for this project. Iowa is neatly laid out. It has 99 counties, all of them have at least 3 neighbors that they're touching. For this project I'm using queen style adjacency, where 2 counties only need to share a single point to be considered adjacent. So they can be diagonal for example. This decision was made arbitrarily. 

## Census housing overview

Okay, the census. This table shows the basic summary of the three variables in this project. The counties in Iowa vary dramatically in terms of their housing. The number of total housing units can range from as little as $1,888$ (Adams County) all the way up to $210,184$ (Polk County). 29 of the 99 total counties have less than $5,000$ total housing units. We can see that, unsurprisingly, the vacant units are far smaller than the total units. For both, the mean is far larger than the median. This is due to the most densely populated county, Polk county. You can see that shown with the enormous jump from the third quartile to the maximum. The large jump in vacancy rate isn't caused by polk county though, it's caused by a far smaller one, Dickinson county. 

## Census housing and vacancy

This slide shows the relationship between total and vacant housing. As one would expect, places with more houses also have more vacant houses by pure magnitude. These variables show an almost perfect correlation with a coefficient around 0.95. This relationship does not hold, however, for vacancy rates which show a mild negative correlation with total housing units. The highest vacancy rates appear in counties with low total housing units overall.

## Spatial dist'n of housing

These two plots show the spatial distributions of housing units and vacancy rates across the state. We can see the extreme discrepancy in housing units here. Almost the entire state is dark outside of a few counties. As for vacancy rates, there appears to be more of a mix with Dickinson county at the top as the big outlier. A lot of the counties lit up on the left are dark on the right, which backs up what we saw on the previous slide. Visually it is unclear if there is evidence of spatial autocorrelation for the vacancy rates, but there does appear to be some grouping. 

## ACS Housing overview

This table is the same one we saw earlier, but for the acs instead of the census. What we see is a near identical shape really, but there are some key differences. Taking note of the extremes for total units here, the minimum is higher than the census with 2011 compared to 1888. The max is lower than the census, with 204 thousand vs 210 thousand.  Same for vacant units. 296 is higher than 274 from the census. 12985 is lower than 13293 from the census. So the distributions are basically the same shape, but don't reach the same highs or lows at the tails. Vacancy rate is a bit different, where the minimum for the acs is lower than the census, with 5% compared to 6%. These results show that the ACS estimates are actually quite good. There's room for improvement, but this is a solid baseline. 

## ACS housing errors

Taking a step away from the estimates, let's examine the errors. This table shows both the standard errors and relative standard errors for the different direct estimates. Relative errors are simply the standard error divided by the estimate itself, so it's a way for us to gauge how large the error is with respect to the magnitude of the direct estimate. This is important as a seemingly small error may actually be very large within the context of the county itself. 

Starting with the actual errors in the first 3 columns... The big thing that should jump out is the extreme difference in magnitude between total and vacant errors. Despite the vacant estimates being so much smaller, their errors are often twice that of the totals. On average, the ratio of the vacant standard error to the total unit standard error is around $2.8$, and goes all the way up to $7.1$. That's without accounting for the vacant estimates being smaller. 

The relative errors is where this truly becomes apparent. The largest relative error for the total estimates is smaller than the smallest relative error for the vacant estimates. The worst case scenario here is an estimate with a standard error a quarter of its size. This is important because the uncertainty of the vacancy rate inherits the uncertainty from both components. We can see this clear as day with the final two columns. They are nearly identical. The vacant estimate standard error is overwhelmingly represented in the rate standard error. 

Reduction of this error is one of the big goals of this project. It's one thing to make the estimates more accurate by reducing the residuals, but we can also make the more precise. 

## ACS response distribution

This slide simply shows how the logit transformation changes the distribution of the response. The left hand plot is like a textbook lognormal distribution. Unimodal with a far right tail. The transformation brings that in a bit, and the result appears fairly normal which is good to see. 

## Autocorrelation

To assess the utility of an ICAR component in the Fay-Herriot model, Moran's I tests were performed on both the ACS response and the Census response separately to test for spatial autocorrelation. For this, the `moran.test` function was used from the `spdep` package on CRAN. For each dataset, two tests were performed under the constant risk hypothesis. One test uses binary neighbor encoding, another uses row standardization.

From the results in the table here, both forms of encoding from both datasets reach the same conclusions at the $alpha = 0.05$ level. There does seem to be evidence of positive autocorrelation of housing vacancy rates under the constant risk hypothesis.

It is worth noting that these tests were primarily used as a diagnostic and a quick check of method feasibility. The risk from incorrectly rejecting the null hypothesis is low, and so additional tests were not performed nor was there any adjustment made to the significance level to account for multiple tests. What these results show is that an ICAR component in the Fay-Herriot model does have some grounding. It isn't being applied to a response with no evidence of spatial autocorrelation. 

## Crop data layer overview

Moving onto the crop data layer. I think these results are kind of just cool to show. The tables here show the top 7 crops by land coverage percent. left hand for USA, right hand for iowa. Interpretation is simple, about 24% of the land in the country is classified by the CDL as shrubland. For corn and soy, about 4-5% each. Iowa though is very different. Almost 40% of the land in that state is classified as corn. About a quarter, 26%, is soybeans. It is extremely hard to understate just how important agriculture is to Iowa. This table is also the primary motivation for why I stick to corn and soy as the proxy for crop land coverage. They are overwhelmingly the most important. 

## Iowa corn distribution

This plot visualizes the corn spatially. Each colored point is an aggregated summary of how many pixels in a 25x25 area is corn. The brighter the point, the more corn. This plot to me is so cool beyond its purpose in this presentation. The dark spots almost all correspond to either cities or rivers in the state. The diagonal line cutting through the center? That's the des moines river. The other diagonal to the right of it? That's Cedar river. The darkness at the county edges on the right? The mississippi river. Same thing on the left? Missouri river. Not relevant to this project at all, but I had to bring it up cause its so interesting to me. One of the coolest things about working with spatial data. Corn in iowa is so abundant that gaps in its distribution can show you where the states rivers are. What a bizarre bit of trivia. 

I should note, I'm unsure of the geographic reasons for that southern triangle lacking much in the way of crops. That area is a combination of regions called the southern crescent and southern arc. 

## Soybean distribution

Moving on, this is the same plot but for soybeans. Noticeably darker than the corn one, but overall follows a very similar spatial distribution. This slides really in here as a companion to the previous one. I think it's very important to understand how these are distributed. This is why I believe the combination of the two crops is best for the crop land coverage covariate. With both being so similar it feels to me that they're each a part of the same signal. I think there is an argument to be made for using either one or the other, however. 

## Crop land coverage summary

This is a county level summary of the crop land covariate itself. Here we get an actual quantification of what we were examining visually before. We can see that, as expected, the coverage of corn is higher than that of soybeans on average. Even at their lowest, however, both crops show fairly high coverage amounts. 6.5% soybeans is quite substantial for the minimum across the entire state. The measures of center are quite shocking as well, with the mean and median for the combined covariate being well above 60%. The typical county in Iowa has over 60% of its land classified as either corn or soy. Even the first quartile of the combined covariate is over 50%. In fact, that biggest jump in this distribution is going from the minimum to the first quartile. 

## Housing vacancy rates vs. cdl

The plot here showcases a big problem with this choice of covariate. It appears to show a minor negative relationship with vacancy rates, though it's not a convincing trend. The points on the plot appear very randomly scattered. This begs the question of why this is even a covariate for the model. This is something that will be explained in more detail in the limitations section, however to keep it brief this is the result of a change in the response topic partway through the semester. The previous response had a far stronger relationship with the crop data layer. Due to the extensive amount of work done on this dataset, it is kept in this report primarily as a showcase of methodology. We'll see the consequences of this relationship later in the results section. 





-------------------------------------------





# Methods

## FH model 1

On this slide is the notation for the traditional fay-herriot model. Let's walk through all of the components here as they're incredibly important. 

The upper equation is for the direct estimate, denoted by Y. We can see it has two parts. Theta, the actual value we're trying to estimate, and a random error epsilon. In our case, Y is the acs estimated vacancy rate for a county. Theta is the true vacancy rate for that county, and the variance of epsilon comes from our converted acs margin of error. As we can see, the epsilon variance is indexed by i. That means every single county gets its own error distribution. Moving into theta, we see a common way to express a regression model. We have an intercept, the covariates and coefficients, and another error term, mu. This one is different from epsilon. This one is the area level random effects. For the traditional FH model, all county random effects come from the same distribution. A Normal distribution with mean 0 and shared variance sigma squared mu. These random effects are assumed identically distributed independent random variables. 

Of note here is that sigma squared mu is the component that facilitates the borrowing of information. It measures the between-county variability in the random effects. This is an estimated variable, it isn't known beforehand. Common implementations estimate it using Restricted Maximum Likelihood, which is what I use in the frequentist approach. 

## FH model 2

This slide shows how those components are actually used. As mentioned earlier, we fit a typical linear regression to the direct estimates. Meanwhile, those variance components fit together to create a shrinkage value. We can see at the bottom how the shrinkage value influences the final fay herriot estimate. The closer the shrinkage value is to 1, the less the direct estimate changes. This occurs when the county random effect is small relative to the overall random effects. The larger it is, the more the shrinkage value approaches 0. This brings the estimate more in line with the regression estimate. 

## Bayesian 1

For the Bayesian formulation, we're going to use the same information but represented in a different way. This slide shows the assumed distributions of Y and theta, in a conditional format. We assume our direct estimates follow a normal distribution, with mean theta and variance sigma squared. Of course, both are indexed at i. So each direct estimate has its own mean and variance. As discussed earlier, that sigma squared i is the known survey variance provided by the acs. 

Theta is what we're trying to estimate, and its assumed distribution is below. Y depends on theta, but theta also depends on its own set of variables. So we have a hierarchical model here. Theta is assumed to follow a normal distribution, with the regression fit being the mean, and shared standard deviation sigma mu. 

Both of these give us the foundation for our bayesian model. Soon we'll introduce the various priors we have for the unknown parameters. Combining all of that together will give us our full posterior distribution. 

The big takeaway here is that this formulation is equivalent to the one from earlier. We're just representing it in a different way. This setup won't generate a shrinkage value, the fay herriot estimates will be calculated differently. However, all of the same uncertainty is captured within these distributions. 

## Bayesian 2

Before we get to priors, let's talk about the spatial random effects. The Moran's I test earlier showed evidence of positive spatial autocorrelation of the housing vacancy rates. This slide shows how we adjust the model for that. For starters, our adjacency matrix. It's a simple binary matrix where a cell at i,j is 1 if county i and county j are adjacent. The value is 0 otherwise. This matrix is done using a queen contiguity, so counties need only share a single point for this value to be 1. That could be a border or a vertex. d_i is simply the number of neighbors for county i. 

As for the spatial random effect, the conditional distribution is shown here. It's a normal distribution centered around the average random effect of the neighboring counties. Its' variance is the overall random effect variance scaled by the number of neighbors. This structure builds a statistical relationship between all of the counties. We allow this relationship between counties to influence the random effects. 

## Bayesian 3

We need prior distributions for all of the unknown values. That's going to be the intercept, the coefficient for the cdl covariate, and the standard deviation of the random effects. For these priors I mostly stuck with the default priors given by brms. For the intercept, that is a t distribution with 3 degrees of freedom, a mean of -2.1 and a standard deviation of 2.5. For the random effects we have a half-student t distribution with 3 degrees of freedom, a mean of 0 and a standard deviation of 2.5. The half student t distribution has a lower bound of 0, preventing any negative values. The same prior distribution was used for the random effect prior and the spatial random effect prior. Brms defaults to the student t distribution as its a fairly uninformative prior with wider tails than the normal distribution, allowing for greater exploration of the parameter space. The default prior for the cdl coefficient is an improper flat prior. That is a uniform distribution over the entire real line. I instead opted for a normal distribution with a mean of 0 and a standard deviation of 1. 

## Model info and prediction calculation

Some info on the modeling itself here. This is for the bayesian models fit using the brms package. All of them are fit with 10 thousand iterations with 5 thousand warmup iterations with 4 chains. That's 20k post warmup iterations. I do not adjust these values case by case depending on model efficiency. 

For the predictions themselves, I pull them from the expected value of the posterior predictive distribution. This is extremely important as we're working with a hierarchical model. Depending on how your extract your predictions you can get very different results that may not represent what you're trying to estimate. The diagram on this slide is from Andrew Heiss, who wrote a full article detailing the various kinds of prediction methods brms features. I need to point out that the notation here is not 1 to 1 with our formulation, but it's close enough to be useful. It's better than any equivalent I would've made. In our case, that mu is our theta. And we can imagine an error term after that beta xi term. 

To explain, posterior predict pulls from the posterior predictive distribution. That sounds like what we want, but it includes the uncertainty from both error terms. One of those being the known survey variance. That's useful if we're trying to look at new realizations of direct estimates, but we're trying to estimate theta. The true housing vacancy rate. 

Thankfully, because we're working with gaussian distributions, the expected value of Y IS theta. So pulling draws from the expected value of Y pulls from the distribution of theta which does not include the known survey variance. This is exactly what we want. This is a very easy thing to mess up, and this decision only changes the variance of the predictions. The means stay the same here. If you pull from the posterior predictive distribution, it can appear that the precision of the estimates is getting worse when its actually improving. I was confused on this for a long time. This article was the thing that finally cleared it all up for me. 


## Predicted logit to vacancy rate

The work on the previous slide simply gives us all of our draws that we need, not the predictions themselves. Each county get its own set of 20,000 post warmup draws. To get estimates for that, we pass those draws through an inverse logit transformation to get them back on the proportion scale and THEN collect the summary metrics we need. On this slide we have the mean as an example, but the same order of operations applies to the standard deviation, percentiles, and so on. Mixing up the order of operations risks getting different results than intended. 

For some help on notation with this equation. "i" represents county i, and j is the index for the draws. So this is taking the mean of all the inverse logit draws of county "i". 






-------------------------------------------





# Results

## Aggregate metrics overview

This slide looks at the high level aggregated results of the models. The top row for the acs work as the baseline values to beat. 

Starting with MSE and MAE, we see all of the FH models show some degree of improvement with respect to the ACS baseline. Interestingly enough, the frequentist model fit by emdi performs the best here. I'm not entirely sure why that's the case really. I was never able to fully figure this out. It's overall a small difference, especially when examined on a per estimate level, but it's definitely worth pointing out. The four bayesian models are all almost entirely equivalent here. On MAE, the intercept only bayesian model is technically the best with the ICAR being the worst, but it's a very small very difference overall.

Looking at the mean standard deviation is where we see more differences show up. For the rest of these columns, I can't use the frequentist FH model anymore as it has no measure of uncertainty per county estimate. So I won't be discussing it any further this slide. Again, we see that all the FH models improve by this metric. Indicating that, on average, precision of estimates is improving across the board. The two models featuring spatial effects show the biggest improvement here, with the ICAR and full model having nearly identical results. 

Interval width is really mean interval width, it's just the average across all the counties. A county's interval width comes from its 95% interval. For the ACS results, that's the 95% confidence interval calculated from the direct estimate and margin of error. For Bayesian, it is the credible interval calculated from the expected value of the posterior predictive distribution. These results say the same thing as the mean standard deviation column, but viewed differently. We see the same improvement, with the two spatial models coming out on top. The full model is technically better than the ICAR model, but its hard to say if that magnitude is meaningful in any way. 

 Interval coverage examines the proportion of counties where the true value from the census is captured by these intervals. It's an alternative way of assessing the quality of an estimate. It's important not to only look at the standard deviation reducing, as that increased precision may cause the resulting interval to no longer capture a true value anymore. If we saw a big drop in interval coverage, that'd be an important tradeoff to consider. However, at least from the aggregated metric, that isn't what we see. All Bayesian models capture the true value of more counties than the original ACS estimates. 

 CRPS is an interesting one. It stands for Continuous Ranked Probability Score. It works as a generalization of mean absolute error, built for probabilistic outputs. Instead of only examining the estimate itself, it looks at how accurate the entire estimated distribution is. So an estimate with a mean closer to the true value may still have a worse CRPS if the distribution is very wide. I'd go into more detail on this but the score is nearly identical across all four models. 

So overall, we're seeing improvement moving to the Fay-Herriot estimates, though it's hard to tell at this point if the various FH models are meaningfully different from one another. 

## Diagnostics 1

Before we go deeper into the results, let's check some convergence diagnostics for the bayesian models. These are summary diagnostics, as these models contain a ton of parameters. Not only do they have the coefficients, but there are spatial parameters estimated for every single county. In that sense, I was interested in diagnostics that'd examine the worst case scenario for each model. So the max rhat, and minimum effective sample size. The medians for effective sample size are also included to give insight into the typical values for the model. 

For rhat I'm sticking to the general rule of thumb here, values near or above 1.01 are cause for concern. None of the models exceed that, thankfully, but the full model gets very close and it's noticeably larger than the others. 

Effective sample size gives us insight into a models sampling efficiency. These are all with respect to the 20 thousand post warmup draws each model got. We see some very different results here. The ICAR model is the most efficient of the bunch, and its median bulk effective sample size has no close second. As for values that raise concern, I would point to the full model. It's minimums are very low relative to the number of post warmup draws. It's no reason to throw it out by any means, but it's reason to look closer at what may be happening. 

## Trace plots

Here we see the trace plots for the full model coefficients. We have the intercept, sdcar which represents the standard deviation of the icar component, and proportion corn or soy. At a glance these trace plots aren't concerning. They appear reasonably dense and none of the chains appear to get stuck anywhere. However, the three trace plots are not all equally promising. sdcar is definitely the most densely packed which is good to see. both the intercept and cdl covariate though are very sparse in comparison. They both do seem to explore the parameter space, but they aren't as tightly packed as I would like to see. Again, nothing worth throwing out the model, but it's concerning. 

I don't show the trace plots for the other models here as I felt it would be redundant and none of them showed behavior worth noting. Considering the summary diagnostic results, I want to focus on the full model here. 

## Pair plots

This set of 9 plots examines the distributions of the coefficient posterior draws and their relationships to one another. The diagonal histograms show the coefficients distribution itself. Of note here is the corn soy coefficient distribution in the bottom right. If you look closely, you can see it straddles zero. Most of the density is negative, but a fair amount of it is positive. That is a big problem, as this distribution is the same one used to determine if this coefficient is meaningful or not. Because it straddles 0, that tells us there isn't substantial enough evidence to indicate a non-zero effect for the crop covariate. 

For the 4 plots on the cardinal directions, we see the relationship sdcar shares with the intercept and crop coefficient. What we see here is what we want to see. It's scattered, which indicates that there isn't obvious evidence of collinearity between sdcar and the other coefficients. In laymens terms, it appears to be bringing its own unique information to the table. 

The two diagonal line plots show what we don't want to see. That's the relationship between the cdl coefficient and the intercept. It's almost a perfect negative correlation between the two. What this tells us is that their values are almost perfectly linked with one another. When one goes up, the other goes down. This is problematic for the crop coefficient, as it can be seen as sharing information with the intercept. It's, in a way, really just functioning as another part of the intercept instead of providing its own meaningful information. 

## Model Coefficients 

Okay, model coefficients. I deeply apologize for this table, I didnt have time to present this better. The colors on the rows correspond to the models themselves, which should hopefully aid in readability. Let's go coefficient by coefficient. 

Starting with the intercept, we have a value of about $-2.055$ for all of the models. This value is mostly stable. Transforming this value into a vacancy rate gives us about an $11%$ baseline vacancy rate, assuming no random effects or crop coverage. This value makes sense, as we saw from the ACS analysis that the vacancy rate had a median of $10.7%$ and a mean of $12%$. So it falls around the center. The only differences we see with the intercept come from its variation, which is a lot smaller for both models with random effects. Dropping from 0.045 to 0.014. This changes the bounds from $(10.5\%, 12.3\%)$ to a tighter $(11.1\%, 11.7\%)$. One interesting tidbit which is promising to see is that the estimate and bounds for the frequentist and bayesian intercept only models are nearly identical, with the exact same bounds at least when looking at 3 decimal points.

Moving onto the area level random effects. The estimated between-county standard deviation of the log-odds is about 0.43. This value describes the distribution that all of the county random effects are pulled from. This value is fairly consistent across the three models with it, jumping between 0.427 and 0.433. 

sdcar is the spatial version of the coefficient. This coefficient describes part of the standard deviation of the spatial random effects. It's only a part of it, as the spatial random effects also depends on the number of neighbors a county has. Because of this difference in construction, it's tough to directly compare the magnitudes of this and the random effect sd despite them filling a very similar role. This value hovers around 0.9, only changing to 0.888 when incorporating the crop covariate. 

As for the crop covariate, we return to our earlier concerns. This value is negative in both models with it, indicating a decrease in the log odds as the crop land coverage increases. For the model with only the CDL, this value is -0.385. It's important to note that this change is from a 1 unit increase in crop proportion, which moves from 0 all the way to 1. Or 0% coverage to 100% coverage. Interpretation of shifts within that range would multiply by the land coverage of interest, like 60%. As for the bounds, that's where the problems arise. We see the lower bound sits at around -0.9, and the upper bound rests around 0.101. Again we see that straddling of 0 here, indicating that there isn't substantial evidence of a non-zero effect from this coefficient. The full model has a larger coefficient value, but is similarly uncertain. Because of this and all the previous diagnostic results, we won't be talking about the cdl coefficient for the rest of the presentation. 

## Example calculations 1

To help aid in the interpretation of the standard deviation coefficients I want to show how all these pieces fit together for an actual prediction. First we'll show the frequentist method then check out the bayesian approach. 

At the top here is the formula we'll be applying, like we discussed earlier. And second are the components that we need. Since this is an intercept only model, we  need the intercept, direct estimate, survey variance and overall random effect variance. 

At the bottom we apply the shrinkage value formula we covered earlier. We get 0.883, indicating to us that we won't be moving from the direct estimate much. 

## Example calculations 2

And here we get our FH estimate in its logit form. We can see that we move the direct estimate in the direction to the regression estimate, but its only a slight adjustment so it doesnt move much. We go from a direct estimate of -2.502 to -2.450. 

Transforming it back to the vacancy rate, we can see we moved from a 7.57% rate to a 7.49% rate. So this is an example of how minor some of these adjustments can be. It isn't always a dramatic change for this model. 

## Example calculations 3

Moving to the bayesian example, both the shared random effects and spatial random effects are calculated in nearly the same way. We have a new component not present in earlier slides now. z grundy in square brackets. This z value is the standardized county specific random effect. It's used in conjunction with the overall random effect coefficient we discussed earlier. 

We can see that despite using the same formula, the actual values of the components slightly differ. Interestingly enough for this example, the values for sigma and z appear to swap between the models. The end result is nearly identical though. None of the three models disagree much on the final output for Grundy County. 

But yeah, there isn't a ton to cover here. It's that simple to calculate these estimates by hand once you get all the model parameters. I want to note that this isn't how I actually calculate these estimates in this project. I use the methodology outlined in the methods section earlier. These examples are more of a showcase of how these various estimated coefficients and parameters interact with one another. 

I find it more useful than just staring at a table of coefficients. 

## Estimate comparisons 

Okay so let's actually do some proper estimate by estimate comparisons. These scatterplots compare the absolute residuals of the baseline ACS model with the two main Bayesian models, intercept only and ICAR. We'll discuss the frequentist plots later. The colors here are a simple guide to tell if a point is above or below the reference line. 

Starting with the top left, this one compares with the acs with the bayesian intercept only model. We can see that as the ACS residuals grow, the intercept only model appears to be reducing them. The scale of that drop doesn't increase as the magnitude of the acs residual grows, but more of the counties show a reduction in residuals. For the smaller residual counties we see more of a tossup. Most of the counties hover pretty close to the reference line though, so it isn't an enormous change by any means. 

For the top right plot, that compares the ACS with the ICAR random effects model. We overall see similar trends, though the ICAR plot seems to, at times, deviate more from the reference line in either direction than the intercept only model. 

We see this in the third plot comparing the icar and intercept only. They're very similar, though in some cases the ICAR increases the residual a fair bit. 

If you were to try and pick a best model just from this it would be tough. Using another model just for this slight change in the residuals in hard to justify I think. The fay herriot definitely helps, but i think there's a fair argument on whether that additional complexity is worth it. We're aren't done yet though. The residuals are only one part of this. 

## Estimate comparisons SD

This is where it gets a bit more interesting to discuss. The big upside of using a Bayesian approach is we can directly see how the standard deviations change. And we can see, for the top two plots, that both show more of a reduction in standard deviation as the acs standard deviation grows. The ICAR plot appears to show a more dramatic effect, with more of a scattered change in standard deviation than the almost perfect curve shown by the intercept only model. This makes the decision a lot more interesting. Not only are we seeing a residual reduction in those high residual counties, we're also seeing an improvement in standard deviations for almost every county.

Comparing the two bayesian models, we can see that the ICAR model shows a reduction in standard deviation for almost all of the counties. For the ones where that isn't the case, we see points very close to the reference line. The difference overall is quite small, however. 

## Estimate comparison freq vs bayes

Finally we compare the absolute residuals of the two intercept only models. This slide is of interest as we can examine that MSE and MAE result from earlier. I can't explain the why, but I can at least examine the estimates. We can see from the correlation coefficient that these estimates are near perfectly correlated, which is what we want to see. We expect these two models to be equivalent. The estimates not being exactly the same is also fine. Though equivalent, the bayesian estimates do still rely on the distribution of the random draws. What's interesting about this isn't that, it's the direction of the inequality. The bayesian estimates have, almost across the board, worse residuals than the frequentist model. One would expect that it'd be more 50/50 on which model performs better if they were different purely due to random chance. This indicates to me that there is some mechanical explanation for this result. No clue what it is though. I didn't perform any hypothesis tests on this or anything, I just think this result is really interesting. 

This does at least tell us that the behavior is overall fine for the bayesian fay herriot implementation though. If there was more of a scattering further from the reference line there would be cause for concern there. 

## Interval chance outcomes

Earlier during the summary metrics i reported "interval coverage rates". That is the metric about which counties have the true census value captured by the models estimate intervals. The value increased for all the FH models, which at a glance can seem like a 100% positive. These two plots show that there's a bit more of a tradeoff here. The colors represent the status of a true value capture per county. Light grey has the acs and model both capturing, dark grey is both of em miss. Blue is the model capturing a value the acs missed, and red is the opposite. Both plots show all four colors. What's interesting is that if you only look at the interval capture metric you'd think that there's no difference between the intercept only and icar models. But this plot shows they disagree a fair bit. They both have the same NET gain of 2, but ICAR gains 5 new counties and loses 3. Whereas the intercept only gains 4 and loses 2. And the ones they gain are a bit different too! 

This plot continues to reinforce what we have seen this entire presentation. This model, at least my implementation, does help but it isnt always better all the time. 

## Examining counties lost

This table, which I'm sorry is a lot, looks at the counties lost in the previous slide. It's 3 counties, Cedar, Dickinson and Henry. Focusing on the residuals first, we can see the three models mostly agree. These aren't counties where a new estimate is entirely crazy and throws us away from the true value. 

When we look at the true rate and intervals, these are situations where two things are happening. One, the acs is capturing a value on the extreme tip of its interval. These aren't cases where the true value was in the center and no longer is. This is a situation where it was barely captured and a slight shift in estimate towards the mean and a tightening of the bounds causes a miss. 

Second, these are counties that fall either at a tail or near a tail of the ACS distribution. The ACS rate distribution has a minimum of 5%, a 1st quartile of 9% and a max of 39.6%. Dickinson IS the most extreme on the high end and not even the acs estimates went high enough. As such, it makes sense that the FH brought those values down towards the mean. The FH model is still inherently shaped by the distribution of the ACS after all. 

Cedar, the top county here, is an interesting case. The intercept only model brings the estimate more in line with the mean, granting a larger residual. However, the implementation of the spatial random effects actually brings it in line with the original estimate. 

As for the case of counties that were won that previously weren't. Due to time constraints I didnt take a look at those, which is an oversight on my part. My hunch is it's a similar situation, but I can't say that for certain. 







-----------------------


# Conclusion

Okay we're nearly at the end here. 

## Limitations

This is a big project, for me, and there is a lot that could have been handled better. First and foremost, the crop data layer covariate. This one is a little disappointing to me. One of the big upsides of the fay-herriot model is the auxiliary covariates, but they aren't magic. Since the FH model has a linear regression component, that fit needs to be good for it to be useful. And the cdl covariate simply didnt have a meaningful relationship with housing vacancy rates. As mentioned previously, this is due to a change in topic. The original response in this project was the proportion of workers in a county that worked in agriculture, where this made a lot more sense. However, that topic isnt one in the decennial census, so it had to be scrapped partway through the semester. 

I do still think this part of the project had value. Working with large raster images is interesting, so I made sure to showcase that in this presentation. I do wish I had the time to find something more appropriate, however. 

Next limitation. this entire project relies on the decennial as a source of truth. This methodology is flawed as it doesnt account for the error in the census itself. According to the US government accountability office, the 2020 census had issues with design shifts, staffing issues and budget uncertainty. They found multiple issues with the 2020 census results. None that touched on the housing vacancy rates in Iowa, but those numbers cant be assumed to be perfect either. On top of that, this methodology is limited to census years. Trying to perform methodologies that span multiple years would be an issue. The further away from the census year you get the less useful those values will be. 

Some other stuff. The focus was on Bayesian version of the fay herriot model, but I did still fit a frequentist model. Only the intercept only one. I did that as a sanity check to assess correct Bayesian implementation. I did not due an equivalent model for the spatial random effects though, so I don't have a way to verify that the results from that model are equivalent to the frequentist version. This decision was a conscious one, I already had too many models to compare. However, it does raise some uncertainty in validity of the spatial random effect results.

Lastly, its a small one but I did rely a lot on packages in R that abstract out almost all of the hard mathematical work here. EMDI implemented the frequentist model, and BRMS functioned as a wrapped for STAN that also had its own icar functionality. I dont think this decision was bad, mind you, it saved me a ton of time and they certainly did a better job than I wouldve been capable of. But it is important to bring up as I am offloading a lot of the intellectual rigor onto these packages. Theres a degree of control you sacrifice by not implementing these models by hand. It's possible doing this manually would have resulted in a deeper understanding of these methods, though personally I think it would have been a poor time sink for a single semester. I think using these packages was the right call, but theres always a give and take. 

## Discussion 

Alright, final slide everyone. Discussion. 

In conclusion, all fay herriot model showed improvement with respect to the MSE and MAE. The frequentist intercept only model was the best performer here, for reasons I dont entirely understand. 

For the Bayesian models, we got to see how they reduce the standard deviations of county estimates. This is a huge benefit to using a Bayesian methodology here. Being able to maintain that measure of uncertainty is a big deal I think and gives this approach a very real niche compared to the frequentist version. 

For stuff that wasnt meaningful, of course is the crop data layer covariate. We saw that it lacked a meaningful relationship with the response, and that carried through to also show diagnostic issues and a coefficient interval straddling zero. 

Lastly, the spatial random effects did appear very meaningful. The ICAR model had very efficient sampling performance and had the best interval width of the models without sacrificing much in the way of residual performance. 

Overall I think it's tough to pick a best model here. It depends on the needs of the statistician I think. The frequentist model is dead simple to fit, though it loses the uncertainty quantification for its estimates. The Bayesian models add complexity but gain that uncertainty. Even the original ACS estimates were very good by default. As always, it comes down to the right tool for job. But I do think this is a very cool model to show off that I didnt know about before. 


And thats that. Thanks for listening to me ramble on for an hour. Happy to take any questions or feedback at this point on. 