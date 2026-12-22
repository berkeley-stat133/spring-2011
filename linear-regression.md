---
title: Linear Regression
kernelspec:
  name: ir
  display_name: R
---

```{code-cell} r
:tag: remove-cell
setwd('data')
# load these here so that their start-up messages are not shown
suppressMessages({library(car); library(mgcv)})
wine = read.csv('wine.data',header=FALSE)
names(wine) = c("Cultivar", "Alcohol", "Malic.acid", "Ash", "Alkalinity.ash",
                "Magnesium", "Phenols", "Flavanoids", "NF.phenols", "Proanthocyanins",
                "Color.intensity","Hue","OD.Ratio","Proline")
wine$Cultivar = factor(wine$Cultivar)
```

## Linear Regression

Linear regression is a very popular procedure for modeling the value of one variable on the value(s) of one or more other variables. The variable that we’re trying to model or predict is known as the dependent variable, and the variables that we use to make predictions are known as independent variables, or covariates. Linear regression makes the assumption that the changes in the dependent variable can be modeled as a monotonic linear function of the independent variables; that is, we assume that a change of a certain amount in the independent variables will result in a change in the dependent variable, and the amount of change in the dependent variable is constant across the range of the independent variables. As a simple example, suppose we’re interested in the relationship between the horsepower of a car (the independent variable) and the miles per gallon of gas (MPG) of the car. When we fit a linear regression model, we’re saying that a change of one horsepower will have the same effect on the MPG regardless of the value of horsepower that we’re changing. In other words, a linear regression model would assume that if we had a car with 100 horsepower, and compared it to a car with 101 horsepower, we’d see the same difference in MPG as if we had a car with 300 horsepower and compared it to a car with 301 horsepower. Relationships like this often hold for a limited range of independent variable values, but the linear regression model assumes that it applies for the entire range of the independent variables.

Even with these limitations, linear regression has proven itself to be a very valuable tool for modeling, and it’s widely used in many branches of research. There are also a variety of diagnostic measures, both numerical and graphical, that can help us to determine whether the regression is doing a good job, so it’s not unreasonable that many people use linear regression as their first tool when trying to model a variable of interest.

## The `lm` command

The `lm` command uses the model-based formula interface that we’ve already seen in the context of lattice graphics. The dependent variable is placed on the left-hand side of the tilde (`~`), and the independent variables are placed on the right-hand side, joined together with plus signs (`+`). When you want to use all the variables in a data frame (except for the dependent variable) as independent variables, you can use a period (`.`) for the right-hand side of the equation.

These models correspond to a mathematical model that looks like this: $$\begin{equation}
y_i = \beta_0 + \beta_1 x_1 + \beta_2 x_2 + {}^{...} + \beta_p x_p + e_i\qquad\mbox{for} i=1,...,n
\end{equation}$$ The $\beta$s represent coefficients that measure how much the dependent variable changes for each unit of change in the independent variable, and are often refered to as the slopes. The term $\beta_0$ is often known as the intercept. (To omit the intercept in a formula in R, insert the term `-1`.) The e’s represent the part of the observed dependent variable that can’t be explained by the regression model, and in order to do hypothesis testing, we assume that these errors follow a normal distribution. For each term in the model, we test the hypothesis that the $\beta$ corresponding to that term is equal to 0, against the alternative that the $\beta$ is different from 0.

To illustrate the use of the `lm` command, we’ll construct a regression model to predict the level of `Alcohol` in the `wine` data set, using several of the other variables as independent variables. First, we’ll run `lm` to create an `lm` object containing all the information about the regression:

```{code-cell} r
wine.lm = lm(Alcohol~Malic.acid+Alkalinity.ash+Proanthocyanins+Color.intensity+
                     OD.Ratio+Proline,data=wine[-1])
```

To see a very brief overview of the results, we can simply view the `lm` object:

```{code-cell} r
wine.lm
```

To get more information about the model, the `summary` function can be called:

```{code-cell} r
summary(wine.lm)
```

The probability levels in the last column of the bottom table are for testing the null hypotheses that the slopes for those variables are equal to 0; that is, we’re testing the null hypothesis that changes in the independent variable will not result in a linear change in the dependent variable. We can see that most of the variables in the model do seem to have an effect on the dependent variable.

One useful measure of the efficacy of a regression model is the multiple R-Squared statistic. This essentially measures the squared correlation of the dependent variable values with the values that the model would predict. The usual interpretation of this statistic is that it measures the fraction of variability in the data that is explained by the model, so values approaching 1 mean that the model is very effective. Since adding more variables to a model will always inflate the R-Squared value, many people prefer using the adjusted R-Squared value, which has been adjusted to account for the number of variables included in the model.

When you pass a model object to the `plot` function, it will display one or more plots that the author of the model fitting function felt were appropriate for studying the effectiveness of the model. For the `lm` object, four plots are created by default:

1.  A plot of residuals versus fitted (predicted) values - The residuals are the part of the dependent variable that the model couldn’t explain, and they are our best available estimate of the error term from the regression model. They’re calculated by subtracting the predicted value from the actual value of the dependent variable. Under the usual assumptions for the linear regression model, we don’t expect the variability of the residuals to change over the range of the dependent variable, so there shouldn’t be any discernable pattern to this plot. Note that outliers in the plot will be labeled by their observation number making it easy to track them down.

2.  A normal quantile-quantile plot of the standardized residuals - For the probabilities we saw in the summary table to be accurate, we have assumed that the errors of the model follow a normal distribution. Thus, we’d expect a normal quantile-quantile plot of the residuals to follow a straight line. Deviations from a straight line could mean that the errors don’t follow a normal distribution.

3.  A scale-location plot - This plot is similar to the residuals versus fitted values plot, but it uses the square root of the standardized residuals. Like the first plot, there should be no discernable pattern to the plot.

4.  A Cook’s distance plot - Cook’s distance is a statistic that tries to identify points which have more influence than other points. Generally these are points that are distant from other points in the data, either for the dependent variable or one or more independent variables. Each observation is represented as a line whose height is indicative of the value of Cook’s distance for that observation. There are no hard and fast rules for interpreting Cook’s distance, but large values (which will be labeled with their observation numbers) represent points which might require further investigation.

Here are the four plots for the `wine.lm` object:

:::{note} Editor's note
In current versions of R, the fourth default plot shows the residuals against the leverage. These
four plots were made with `plot(wine.lm,which=1:4)`.
:::

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:tag: remove-input
par(mfrow=c(2,2))
plot(wine.lm,which=1:4)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

## Using the model object

The design of the R modeling functions makes it very easy to do common tasks, regardless of the method that was used to model the data. We’ll use `lm` as an example, but most of these techniques will work for other modeling functions in R. We’ve already seen that the `plot` function will produce useful plots after a model is fit. Here are some of the other functions that are available to work with modeling objects. In each case, the modeling object is passed to the function as its first argument.

1.  Coefficients - The `coef` function will return a vector containing the coefficients that the model estimated, in this case, the intercept and the slopes for each of the variables:

    ```{code-cell} r
    coef(wine.lm)
    ```

2.  Predicted Values - The `predict` function, called with no additional arguments, will return a vector of predicted values for the observations that were used in the modeling process. To get predicted values for observations not used in building the model, a data frame containing the values of the observations can be passed to `predict` through the `newdata=` argument. The variables in the data frame passed to `predict` must have the same names as the variables used to build the model. For example, to get a predicted value of `Alcohol` for a mythical wine, we could use a statement like this:

    ```{code-cell} r
    predict(wine.lm,newdata=data.frame(Malic.acid=2.3,Alkalinity.ash=19,
                 Proanthocyanins=1.6,Color.intensity=5.1,OD.Ratio=2,6,Proline=746.9))
    ```

    :::{note} Editor's note
    `OD.Ratio=2,6` is a typing error, most likely for `OD.Ratio=2.6`. R uses 2 and ignores the 6. With
    2.6 the predicted value is 13.02.
    :::

3.  Residuals - The `residuals` function will return a vector of the residuals from a model.

In addition, the `summary` function, which is usually used to display a printed summary of a model, often contains useful information. We can see what it contains by using the `names` function:

```{code-cell} r
names(summary(wine.lm))
```

## Regression Diagnostics

Two statistics which have proven to be useful in identifying influential observations are Cook’s distance and a statistic known as the hat statistic. Cook’s distance is calculated for each observation by comparing the results of the regression with that observation included to the results when that particular observation is removed. Thus, it can find observations which are outliers with regard to both the dependent variables and the independent variables. In R, the `cooks.distance` function calculates the statistics given an `lm` model object. The hat statistic is based entirely on the independent variables of the model, so it focuses on observations which are distant from the others with regard to the independent variables in the model. In R, the `lm.influence` function will return a list, including a component named `hat`, which contains the hat statistic. For simple regressions, with just one independent variable, influential observations are usually at the far reaches of the range of either the dependent or independent variables. For example, for the `wine.lm` model, `Proline` was one of the independent variables which seemed effective in predicting alcohol. Let’s perform a simple regression using this variable, and then plot the results, highlighting those points that had unusually high Cook’s distances or hat statistic values:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 8)
pdf.options(width = 6, height = 8)
```

```{code-cell} r
:label: fig-infl
:class: plot-below
simple.lm = lm(Alcohol~Proline,data=wine)
cooks = cooks.distance(simple.lm)
hat =  lm.influence(simple.lm)$hat
par(mfrow=c(2,1))
plot(wine$Proline,wine$Alcohol,col=ifelse(cooks > quantile(cooks,.90),'red','black'))
plot(wine$Proline,wine$Alcohol,col=ifelse(hat > quantile(hat,.90),'blue','black'))
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

The plots are displayed below:

![](#fig-infl)

In the top graph, the points displayed in red represent the observations with large Cook’s distances; in the bottom graph, the blue points are those with high hat statistic values. Of course, with more variables in the model, things are not so simple. Let’s look at a plot of predicted values versus actual values for the full regression model for this data, using the same coloring conventions:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 8)
pdf.options(width = 6, height = 8)
```

```{code-cell} r
:label: fig-infl1
:class: plot-below
cooks = cooks.distance(wine.lm)
hat = lm.influence(wine.lm)$hat
par(mfrow=c(2,1))
plot(wine$Alcohol,predict(wine.lm),col=ifelse(cooks > quantile(cooks,.9),'red','black'))
plot(wine$Alcohol,predict(wine.lm),col=ifelse(hat > quantile(hat,.9),'blue','black'))
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

Here are the plots:

![](#fig-infl1)

The extreme Cook’s distance points seem to congregate at the outer edges of the predicted values, but the extreme hat statistics points don’t follow a simple pattern. In practice, many statisticians use the rule of thumb that Cook’s distances bigger than the 10th percentile of an F distribution with p and n-p degrees of freedom represent potential problems, where n is the number of observations, and p is the number of parameters estimated. For the wine data, that cutoff point can be calculated as follows:

```{code-cell} r
qf(.1,7,178-7)
```

In fact, for this data set none of the Cook’s distances are greater than this value.

For the hat statistic, a cutoff of $2 * p/n$ has been proposed; for the wine data this corresponds to a value of 0.079. With the wine example, there are ten such points. Plotting each independent variable against the dependent variable, and highlighting the extreme points in orange helps to show where these points are:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 7, repr.plot.height = 9)
pdf.options(width = 7, height = 9)
```

```{code-cell} r
:tag: remove-output
par(mfrow=c(3,2))
sapply(names(coef(wine.lm)[-1]),
   function(x)plot(wine[[x]],wine$Alcohol,
                   col=ifelse(hat >.0786 ,'orange','black'),xlab=x))
```

```{code-cell} r
:tag: remove-input
:label: fig-winehat
:class: plot-below
par(mfrow=c(3,2))
invisible(sapply(names(coef(wine.lm)[-1]),
   function(x)plot(wine[[x]],wine$Alcohol,
                   col=ifelse(hat >.0786 ,'orange','black'),xlab=x)))
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

Here are the plots:

![](#fig-winehat)

## Collinearity

Another problem which might occur when using linear regression is known as collinearity. This problem occurs when the independent variables are so highly correlated that they contain redundant information, which confuses the regression process. When data is collinear, the standard errors of the parameter estimates get very large, and removing one or two variables may make the coefficients change dramatically. In addition, collinearity can mask important relationships in the data. The classic data set to illustrate collinearity is known as the Longley data set, available in R under the name `longley`. This data set contains a variety of measurements about the population of the US in an attempt to predict employment. Let’s take a look at the result of regressing `Employed` against the other variables in the Longley data set:

```{code-cell} r
lreg = lm(Employed ~ .,data=longley)
summary(lreg)
```

On the surface, nothing seems wrong – in fact, with an adjusted R-squared of .9925, it seems great. We can see the problem with the data by looking at the pairwise scatterplots, using the `pairs` function:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 7, repr.plot.height = 7)
pdf.options(width = 7, height = 7)
```

```{code-cell} r
:label: fig-lpairs
:class: plot-below
pairs(longley)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

Here’s the plot:

![](#fig-lpairs)

Many of the variables seem to be correlated with each other, so it’s difficult to see which is causing the problem. A statistic known as VIF (Variance Inflation Factor) can be very useful in situations like this. In R, the `vif` function in the `car` package will provide this statistic. Before using `vif` on the Longley data, let’s look at the wine data we used previously:

```{code-cell} r
wine.lm = lm(Alcohol~.,data=subset(wine,select=-Cultivar))
library(car)
vif(wine.lm)
```

None of the inflation factors is bigger than 10, which indicates collinearity is not a problem with the data set, confirmed by looking at the pairs plot for the wine data set:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 10, repr.plot.height = 10)
pdf.options(width = 10, height = 10)
```

```{code-cell} r
:tag: remove-input
pairs(subset(wine,select=-Cultivar))
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

There does seem to be a linear relationship between Flavanoids and Phenols – not surprisingly those two variables have the highest VIFs.

Now let’s return to the Longley data.

```{code-cell} r
vif(lreg)
```

The two largest VIFs are for GNP and Year. Let’s eliminate them from the model, and see how the VIFs change:

```{code-cell} r
lreg1 = lm(Employed ~ .,data=subset(longley,select=-c(GNP,Year)))
summary(lreg1)
```

```{code-cell} r
vif(lreg1)
```

The reduced model is probably more realistic than the full model, but GNP.deflator and Population are still highly correlated

```{code-cell} r
with(longley,cor(GNP.deflator,Population))
```

Removing GNP.deflator results in a model that seems to make sense:

```{code-cell} r
lreg2 = lm(Employed ~ .,data=subset(longley,select=-c(GNP,Year,GNP.deflator)))
summary(lreg2)
```

```{code-cell} r
vif(lreg2)
```

Now let’s look at some alternatives to ordinary linear regression.

## Generalized Additive Models (`gam`)

One of the most useful alternative methods to regression is known as a generalized additive model. Instead of fitting a single linear parameter to try to explain the relationship between independent variables and dependent variables, GAM models perform spline smooths on selected variables, and use these smoothed versions of the independent variables to try to explain the values of the dependent variables. To try to make the information from the analysis similar to the familiar `lm` output, an estimated number of degrees of freedom is calculated for each variable, based on how different the fitted spline smooth for that variable is from the strictly linear relationship that `lm` uses for prediction, and an F-statistic is produced for each independent variable to test whether the smoothed version of the variable made a significant contribution to the predicted value of the dependent variable. In R, the `gam` function is provided by the `mgcv` library. This library also provides the `s` function, which is used by `gam` to identify the variables that should be smoothed before they are used to predict the dependent variable. Without prior knowledge, it’s not unreasonable to try smoothing on all the variables. We can fit a gam model by using the same formula as we used with `lm`, passing each variable in the model to the `s` function:

```{code-cell} r
library(mgcv)
wine.gam = gam(Alcohol~s(Malic.acid)+s(Alkalinity.ash)+
               s(Proanthocyanins)+s(Color.intensity)+
               s(OD.Ratio)+s(Proline),data=wine[-1])
wine.gam
```

Like the `lm` function, `gam` provides a more familiar table when the `summary` method is invoked:

```{code-cell} r
summary(wine.gam)
```

The relative importance of the variables has changed somewhat from the linear regression results. Notice that the adjusted R-squared value is 0.692, as compared to 0.575 for linear regression, showing an improvement in prediction by using the smoothed versions of the independent variable.

Applying the `plot` function to a `gam` model is often the most useful part of the analysis. The plots produced show how the independent variable was smoothed before fitting, so a straight (or nearly straight) line for a particular variable means a truly linear relationship was found, while deviations from linearity describe the nature of non-linear relationships that exist. Here’s the results of using `plot` on our `gam` model. For convenience, I’ve put all the plots in a single graphic; in practice, you might want to examine each plot separately. I’ve used the `par` function to adjust the margins so that the individual plots will be a little larger:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 7, repr.plot.height = 8)
pdf.options(width = 7, height = 8)
```

```{code-cell} r
:label: fig-winegam
:class: plot-below
par(mfrow=c(3,2),mar=c(2,4,1,2)+.1,oma=c(0,0,4,0),xpd=FALSE)
plot(wine.gam)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

Here’s the plot:

![](#fig-winegam)

For the variables `Malic.acid` and `OD.ratio`, the relationships do seem to be linear; this is supported by the fact that `gam` only used a single degree of freedom to fit these terms. For some of the other variables, it’s clear that linear relationships hold only over a limited range of the data. The `Alkalinity.ash` plot is particularly interesting, but it may indicate oversmoothing.

## Recursive Partitioning

We’ve already seen how recursive partitioning can be used for classification, but it can also be used for regression if the dependent variable passed to `rpart` is not a factor. When used for regression, `rpart` follows a similar strategy as for classification; each variable is tested for all possible splits, looking for large separation between the dependent variable values for one side of the split as opposed to the other. As is the case for classification, `rpart` presents its results as a tree, with terminal nodes representing the best prediction the model can provide. Here are the results of using recursive partitioning on the `wine` data frame to predict `Alcohol`. I’m using a period on the right hand side of the model to indicate that `rpart` should consider all of the variables in the data frame (except `Cultivar`):

```{code-cell} r
library(rpart)
wine.rpart = rpart(Alcohol ~ . ,data=wine[-1])
wine.rpart
```

Since `rpart` doesn’t actually estimate any coefficients, we can’t produce a table of hypothesis tests as we did for `lm` or `gam`, but we can get a sort of multiple R-squared value by squaring the correlation between the true value of the dependent variable and the value that `rpart` predicts:

```{code-cell} r
cor(wine$Alcohol,predict(wine.rpart))^2
```

This unadjusted R-squared value is a little higher than the adjusted R-squared value from the `gam` model.

## Comparison of the 3 Methods

A very simple way to get an idea of how the three methods compare with each other is to make a plot of predicted versus actual values for the three methods, using a different color for each:

```{code-cell} r
:label: fig-compare
:class: plot-below
plot(predict(wine.lm),wine$Alcohol,col='red',xlab='Predicted',ylab='Actual')
points(predict(wine.gam),wine$Alcohol,col='blue')
points(predict(wine.rpart),wine$Alcohol,col='green')
legend('topleft',legend=c('lm','gam','rpart'),col=c('red','blue','green'),
       pch=1,cex=.8)
```

Here’s the plot:

![](#fig-compare)

:::{note} Editor's note
Here `wine.lm` is the model from the section on collinearity, which uses all of the variables. The
`gam` model uses six of them. To compare the same variables, first repeat the first `lm` command
of this chapter. The plot looks almost the same.
:::
