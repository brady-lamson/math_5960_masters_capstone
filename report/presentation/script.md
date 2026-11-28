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