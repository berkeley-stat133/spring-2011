---
title: Analysis of Variance
kernelspec:
  name: ir
  display_name: R
---

```{code-cell} r
:tag: remove-cell
setwd('data')
wine = read.csv('wine.data',header=FALSE)
names(wine) = c("Cultivar", "Alcohol", "Malic.acid", "Ash", "Alkalinity.ash",
                "Magnesium", "Phenols", "Flavanoids", "NF.phenols", "Proanthocyanins",
                "Color.intensity","Hue","OD.Ratio","Proline")
wine$Cultivar = factor(wine$Cultivar)
set.seed(1734)
```

## Analysis of Variance

In its simplest form, analysis of variance (often abbreviated as ANOVA), can be thought of as a generalization of the t-test, because it allows us to test the hypothesis that the means of a dependent variable are the same for several groups, not just two as would be the case when using a t-test. This type of ANOVA is known as a one-way ANOVA.

In cases where there are multiple classification variables, more complex ANOVAs are possible. For example, suppose we have data on test scores for students from four schools, where three different teaching methods were used. This would describe a two-way ANOVA. In addition to asking whether the means for the different schools were different from each other, and whether the means for the different teaching methods were different from each other, we could also investigate whether the differences in teaching methods were different depending on which school we looked at. This last comparison is known as an interaction, and testing for interactions is one of the most important uses of analysis of variance.

Before getting to the specifics of ANOVA, it may be useful to ask why we perform an analysis of variance if our interest lies in the differences between means. If we were to concentrate on the differences between the means, we would have many different comparisons to make, and the number of comparisons would increase as we increased the number of groups we considered. Thus, we’d need different tests depending on how many groups we were looking at. The reasoning behind using variance to test for differences in means is based on the following idea: Suppose we have several groups of data, and we calculate their variance in two different ways. First, we put together all the data, and simply calculate its variance disregarding the groups from which the data arose. In other words, we evaluate the deviations of the data relative to overall mean of the entire data set. Next, we calculate the variance by adding up the deviations around the mean of each of the groups. The idea of analysis of variance is that if the two variance calculations give us very similar results, then each of the group means must have been about the same, because using the group means to measure variation didn’t result in a big change than from using the overall mean. But if the overall variance is bigger than the variance calculated using the group means, then at least one of the group means must have been different from the overall mean, so it’s unlikely that the means of all the groups were the same. Using this approach, we only need to compare two values (the overall variance, and the variance calculated using each of the group means) to test if any of the means are different, regardless of how many groups we have.

To illustrate how looking at variances can tell us about differences in means, consider a data set with three groups, where the mean of the first group is 3, and the mean for the other groups is 1. We can generate a sample as follows:

```{code-cell} r
mydf = data.frame(group=rep(1:3,rep(10,3)),x=rnorm(30,mean=c(rep(3,10),rep(1,20))))
```

Under the null hypothesis of no differences among the means, we can center each set of data by the appropriate group mean, and then compare the data to the same data centered by the overall mean. In R, the `ave` function will return a vector the same length as its’ input, containing summary statistics calculated by grouping variables. Since `ave` accepts an unlimited number of grouping variables, we must identify the function that calculates the statistic as the `FUN=` argument. Let’s look at two histograms of the data, first centered by the overall mean, and then by the group means. Recall that under the null hypothesis, there should be no difference.

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 7)
pdf.options(width = 6, height = 7)
```

```{code-cell} r
:label: fig-hists
:class: plot-below
ovall = mydf$x - mean(mydf$x)
group = mydf$x - ave(mydf$x,mydf$group,FUN=mean)
par(mfrow=c(2,1))
hist(ovall,xlim=c(-2,2.5))
hist(group,xlim=c(-2,2.5))
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

![](#fig-hists)

Notice how much more spread out the data is when we centered by the overall mean. To show that this isn’t a trick, let’s generate some data for which the means are all equal:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 7)
pdf.options(width = 6, height = 7)
```

```{code-cell} r
:label: fig-hists1
:class: plot-below
mydf1 = data.frame(group=rep(1:3,rep(10,3)),x=rnorm(30))
ovall = mydf1$x - mean(mydf1$x)
group = mydf1$x - ave(mydf1$x,mydf1$group,FUN=mean)
par(mfrow=c(2,1))
hist(ovall,xlim=c(-2.5,3.2))
hist(group,xlim=c(-2.5,3.2))
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

![](#fig-hists1)

Notice how the two histograms are very similar.

To formalize the idea of a one-way ANOVA, we have a data set with a dependent variable and a grouping variable. We assume that the observations are independent of each other, and the errors (that part of the data not explained by an observation’s group mean) follow a normal distribution with the same variance for all the observations. The null hypothesis states that the means of all the groups are equal, against an alternative that at least one of the means differs from the others. We can test the null hypothesis by taking the ratio of the variance calculated in the two ways described above, and comparing it to an F distribution with appropriate degrees of freedom (more on that later).

In R, ANOVAs can be performed with the `aov` command. When you are performing an ANOVA in R, it’s very important that all of the grouping variables involved in the ANOVA are converted to factors, or R will treat them as if they were just independent variables in a linear regression.

As a first example, consider once again the `wine` data frame. The `Cultivar` variable represents one of three different varieties of wine that have been studied. As a quick preliminary test, we can examine a dotplot of `Alcohol` versus Cultivar:

```{code-cell} r
:tag: remove-input
library(lattice)
dotplot(Cultivar~Alcohol,data=wine)
```

It does appear that there are some differences, even though there is overlap. We can test for these differences with an ANOVA:

```{code-cell} r
wine.aov = aov(Alcohol~Cultivar,data=wine)
wine.aov
```

```{code-cell} r
summary(wine.aov)
```

The `summary` function displays the ANOVA table, which is similar to that produced by most statistical software. It indicates that the differences among the means are statistically significant. To see the values for the means, we can use the `aggregate` function:

```{code-cell} r
aggregate(wine$Alcohol,wine['Cultivar'],mean)
```

The default plots from an `aov` object are the same as those for an `lm` object. They’re displayed below for the `Alcohol`/`Cultivar` ANOVA we just calculated:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:tag: remove-input
par(mfrow=c(2,2))
plot(wine.aov)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

## Multiple Comparisons

In the previous example, notice that the test for `Cultivar` is simply answering the question “Are there any significant differences among the cultivars?”. This is because the F-test which is used to determine significant is based on the two different ways of calculating the variance, not on any particular differences among the means. Having seen that there is a significant effect for `Cultivar` in the previous example, a natural questions is “Which cultivars are different from each other”. One possibility would be to look at all possible t-tests between the levels of the cultivar, i.e. do t-tests for 1 vs. 2, 1 vs. 3, and 2 vs. 3. This is a very bad idea for at least two reasons:

1.  One of the main goals of ANOVA is to combine together all our data, so that we can more accurately estimate the residual variance of our model. In the previous example, notice that there were 175 degrees of freedom used to estimate the residual variance. Under the assumptions of ANOVA, the variance of the dependent variable doesn’t change across the different levels of the independent variables, so we can (and should) use the estimate from the ANOVA for all our tests. When we use a t-test, we’ll be estimating the residual variance only using the observations for the two groups we’re comparing, so we’ll have fewer degrees of freedom, and less power in determining differences.

2.  When we’re comparing several groups using t-tests, we have to look at all possible combinations among the groups. This will sometimes result in many tests, and we can no longer be confident that the probability level we use for the individual tests will hold up across all of those comparisons we’re making. This is a well-known problem in statistics, and many techniques have been developed to adjust probability values to handle this case. However, these techniques tend to be quite conservative, and they may prevent us from seeing differences that really exist.

To see how probabilities get adjusted when many comparisons are made, consider a data set on the nitrogen levels in 5 varieties of clover. We wish to test the hypothesis that the nitrogen level of the different varieties of clover is the same.

:::{note} Editor's note
The data has six varieties, or strains, of clover. Below, "country names" means the strain names.
:::

```{code-cell} r
clover = read.table('clover.txt',header=TRUE)
clover.aov = aov(Nitrogen~Strain,data=clover)
summary(clover.aov)
```

Let’s say that we want to look at all the possible t-tests among pairs of the 6 strains. First, we can use the `combn` function to show us all the possible 2-way combinations of the strains:

```{code-cell} r
combs = combn(as.character(unique(clover$Strain)),2)
combs
```

Let’s focus on the first column:

```{code-cell} r
x = combs[,1]
tt = t.test(Nitrogen~Strain,data=clover[clover$Strain %in% x,])
names(tt)
```

:::{note} Editor's note
The original command was `t.test(Nitrogen~Strain,data=clover)`. It stops with an error, because a
t-test compares exactly two groups. The command above uses the two strains in `x`.
:::

This suggests a function which would return the probability for each combination of strains:

```{code-cell} r
gettprob = function(x)t.test(Nitrogen~Strain,
             data=clover[clover$Strain %in% x,])$p.value
```

We can get the probabilities for all the tests, and combine them with the country names for display:

```{code-cell} r
probs = data.frame(t(combs),probs=apply(combs,2,gettprob))
probs
```

These probabilities are for the individual t-tests, each with an alpha level of 0.05, but that doesn’t guarantee that the experiment-wise alpha will be .05. We can use the `p.adjust` function to adjust these probabilities:

```{code-cell} r
probs = data.frame(probs,adj.prob=p.adjust(probs$probs,method='bonferroni'))
probs
```

Notice that many of the comparisons that seemed significant when using the t-test are no longer significant. Plus, we didn’t take advantage of the increased degrees of freedom. One technique that uses all the degrees of freedom of the combined test, while still correcting for the problem of multiple comparisons is known as Tukey’s Honestly Significant Difference (HSD) test. The `TukeyHSD` function takes a model object and the name of a factor, and provides protected probability values for all the two-way comparisons of factor levels. Here’s the output of `TukeyHSD` for the clover data:

```{code-cell} r
tclover = TukeyHSD(clover.aov,'Strain')
tclover
```

```{code-cell} r
class(tclover)
```

```{code-cell} r
names(tclover)
```

```{code-cell} r
class(tclover$Strain)
```

These probabilities seem more reasonable. To combine these results with the previous ones, notice that `tclover$Strain` is a matrix, with row names indicating the comparisons being made. We can put similar row names on our earlier results and then merge them:

```{code-cell} r
row.names(probs) = paste(probs$X2,probs$X1,sep='-')
probs = merge(probs,tclover$Strain[,'p adj',drop=FALSE],by=0)
probs
```

Finally, we can display the probabilities without scientific notation as follows:

```{code-cell} r
format(probs,scientific=FALSE)
```

:::{note} Editor's note
This table has 11 of the 15 comparisons. In the other four, `TukeyHSD` names the strains in the
opposite order, for example `3DOK5-3DOK4` and not `3DOK4-3DOK5`, so `merge` leaves them out.
:::

By using all of the data to estimate the residual error, Tukey’s HSD method actually reports some of the probabilities as even lower than the t-tests.

## Two-Way ANOVA

To express the idea of an interaction in the R modeling language, we need to introduce two new operators. The colon (`:`) is used to indicate an interaction between two or more variables in model formula. The asterisk (`*`) is use to indicate all main effects and interactions among the variables that it joins. So, for example the term `A*B` would expand to the three terms `A`, `B`, and `A:B`. As an example of a two-way ANOVA, consider a study to determine the effects of physical activity on obesity. Subjects were rated for their physical activity on a three point scale with 1=not very active, 2=somewhat active, and 3=very active. In addition, the race (either 1 or 2) of the participant was recorded, along with their Body Mass Index (BMI). We want to answer the following three questions:

1.  Were the means for BMI the same for the two races?

2.  Were the means for BMI the same for the three activity levels?

3.  Is the effect of activity level different depending on race?, or equivalently Is the effect of race different depending on activity level?

The first two questions can be answered by looking at the `race` and `activity` main effects, while the third question describes the `race` by `activity` interaction. The data can be found at <http://www.stat.berkeley.edu/classes/s133/data/activity.csv>. Here are the R statements to run the ANOVA:

```{code-cell} r
activity = read.csv('activity.csv')
activity$race = factor(activity$race)
activity$activity = factor(activity$activity)
activity.aov = aov(bmi~race*activity,data=activity)
summary(activity.aov)
```

Notice that there are two degrees of freedom for `activity` – this means two parameters will be estimated in order to explain `activity`’s effect on `bmi`. Unlike linear regression, where only a single parameter is estimated, and the only relationship that can be fit is a linear one, using two parameters (to account for the three levels of activity) provides more flexibility than would be possible with linear regression.

To see if the analysis was reasonable, we can look at the default plots:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:tag: remove-output
plot(activity.aov)
```

```{code-cell} r
:tag: remove-input
:label: fig-activity
:class: plot-below
par(mfrow=c(2,2))
plot(activity.aov)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

The graphs appear below:

![](#fig-activity)

There seems to some deviation from normality when looking at the Normal Q-Q plot (recall that, if the residuals did follow a normal distribution, we would see a straight line.) When this situation arises, analyzing the logarithm of the dependent variable often helps. Here are the same results for the analysis of `log(bmi)`:

```{code-cell} r
activity1.aov = aov(log(bmi)~race*activity,data=activity)
summary(activity1.aov)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:tag: remove-output
plot(activity1.aov)
```

```{code-cell} r
:tag: remove-input
:label: fig-activity1
:class: plot-below
par(mfrow=c(2,2))
plot(activity1.aov)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

![](#fig-activity1)

The Q-Q plot looks better, so this model is probably more appropriate. We can see both main effects as well as the interaction are significant. To see what’s happening with the main effects, we can use `aggregate`:

```{code-cell} r
aggregate(log(activity$bmi),activity['race'],mean)
```

```{code-cell} r
aggregate(log(activity$bmi),activity['activity'],mean)
```

Race 2 has higher values of BMI than race 1, and BMI decreases as the level of activity increases.

To study the interaction, we could use aggregate, passing both `race` and `activity` as the second argument:

```{code-cell} r
aggregate(log(activity$bmi),activity[c('race','activity')],mean)
```

The arrangement of the output from `tapply` may be more helpful:

```{code-cell} r
tapply(log(activity$bmi),activity[c('race','activity')],mean)
```

It’s usually difficult to judge relationships like this from a table. One useful tool in this case is an interaction plot. An interaction plot has one point for each combination of the factors defined by an interaction. The x-axis represents the levels of one of the factors, and the y-axis represents the mean of the dependent variable, and a separate line is drawn for each level of the factor not represented on the x-axis. While it wouldn’t be too hard to produce such a plot with basic commands in R, the process is automated by the `interaction.plot` function. The first argument to this function is the factor to appear on the x-axis; the second is the factor which will define the multiple lines being drawn, and the third argument is the dependent variable. By default, `interaction.plot` uses the mean for its display, but you can provide a function of your own choosing through the `fun=` argument. For the activity data, we can produce an interaction plot with the following code:

```{code-cell} r
:label: fig-actint
:class: plot-below
with(activity,interaction.plot(activity,race,log(bmi)))
```

Here’s the plot:

![](#fig-actint)

It can be seen that the interaction is due to the fact that the slope of the line for race 2 is steeper than the line for race 1.

## Another Example

This example has to do with iron retention in mice. Two different treatments, each at three different levels, were fed to mice. The treatments were tagged with radioactive iron, so that the percentage of iron retained could be measured after a fixed period of time. The data is presented in a table as follows:

```
----------------------------------------------------
         Fe2+                            Fe3+
----------------------------------------------------
high   medium   low       high    medium      low
----------------------------------------------------
0.71    2.20    2.25      2.20      4.04      2.71
1.66    2.93    3.93      2.69      4.16      5.43
2.01    3.08    5.08      3.54      4.42      6.38
2.16    3.49    5.82      3.75      4.93      6.38
2.42    4.11    5.84      3.83      5.49      8.32
2.42    4.95    6.89      4.08      5.77      9.04
2.56    5.16    8.50      4.27      5.86      9.56
2.60    5.54    8.56      4.53      6.28     10.01
3.31    5.68    9.44      5.32      6.97     10.08
3.64    6.25   10.52      6.18      7.06     10.62
3.74    7.25   13.46      6.22      7.78     13.80
3.74    7.90   13.57      6.33      9.23     15.99
4.39    8.85   14.76      6.97      9.34     17.90
4.50   11.96   16.41      6.97      9.91     18.25
5.07   15.54   16.96      7.52     13.46     19.32
5.26   15.89   17.56      8.36     18.40     19.87
8.15   18.30   22.82     11.65     23.89     21.60
8.24   18.59   29.13     12.45     26.39     22.25
----------------------------------------------------
```

Thus, before we can perform analysis on the data, it needs to be rearranged. To do this, we can use the `reshape` function. Since there are two different sets of variables that represent the change in the factors of the experiment, we first read in the data (skipping the header), and create two groups of variables in our call to reshape:

```{code-cell} r
iron0 = read.table('iron.txt',skip=5,nrows=18)
names(iron0) = c('Fe2high','Fe2medium','Fe2low','Fe3high','Fe3medium','Fe3low')
iron1 = reshape(iron0,varying=list(1:3,4:6),direction='long')
head(iron1)
```

After examining the data, it can be seen that the low, medium, and high values have been translated into values 1, 2, and 3 in the variable `time`. The id variable is created to help us see which line each observation came from, which is not relevant in this case, since the table was just used to present the data, and the values in the table don’t represent repeated measures on the same experimental unit.

:::{note} Editor's note
In this data, 1 is high, 2 is medium and 3 is low. The labels added below use this order.
:::

Next, we eliminate the `id` column, rename the column named “`time`” and further reshape the data to represent the two treatments:

```{code-cell} r
iron1$id = NULL
names(iron1)[1] = 'level'
iron = reshape(iron1,varying=list(2:3),direction='long')
head(iron)
```

All that’s left is to remove the `id` column and to rename `time` and `Fe2high`:

```{code-cell} r
iron$id = NULL
names(iron)[2:3] = c('treatment','retention')
head(iron)
```

Once the data has been reshaped, it’s essential to make sure that the independent variables are correctly stored as factors:

```{code-cell} r
sapply(iron,class)
```

Since `treatment` and `level` are not factors, we must convert them:

```{code-cell} r
iron$treatment = factor(iron$treatment,labels=c('Fe2+','Fe3+'))
iron$level = factor(iron$level,labels=c('high','medium','low'))
head(iron)
```

Now we can perform the ANOVA:

```{code-cell} r
iron.aov = aov(retention ~ level*treatment,data=iron)
summary(iron.aov)
```

Before proceeding further, we should examine the ANOVA plots to see if the data meets the assumptions of ANOVA:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:tag: remove-input
par(mfrow=c(2,2))
plot(iron.aov)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

Both the normal Q-Q plot and the scale-location plot indicate problems similar to the previous example, and a log transformation is once again suggested. This is not unusual when data is measured as percentages or ratios.

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:label: fig-ironlplots
:class: plot-below
ironl.aov = aov(log(retention) ~ level*treatment,data=iron)
par(mfrow=c(2,2))
plot(ironl.aov)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

![](#fig-ironlplots)

The plots look much better, so we’ll continue with the analysis of the log of retention.

```{code-cell} r
:tag: remove-input
summary(ironl.aov)
```

Since there were only two levels of treatment, the significant treatment effect means the two treatments were different. We can use the `TukeyHSD` function to see if the different levels of the treatment were different:

```{code-cell} r
TukeyHSD(ironl.aov,'level')
```

It appears that the high level had much lower retention values than the other two levels:

```{code-cell} r
aggregate(log(iron$retention),iron['level'],mean)
```

Although there was no significant interaction, an interaction plot can still be useful in visualizing what happens in an experiment:

```{code-cell} r
:label: fig-ironint
:class: plot-below
interaction.plot(iron$level,iron$treatment,log(iron$retention))
```

![](#fig-ironint)

## More Complex Models

When working with the `wine` data frame, we’ve separated the categorical variable (`Cultivar`) from the continuous variable for pedagogical reasons, but the `aov` function can accomodate both in the same model. Let’s add the `Cultivar` variable to the regression model we’ve previously worked with:

```{code-cell} r
wine.new = lm(Alcohol~Cultivar+Malic.acid+Alkalinity.ash+Proanthocyanins+Color.intensity+OD.Ratio+Proline,data=wine)
summary(wine.new)
```

One problem with the summary display for models like this is that it’s treating our factor variable (`Cultivar`) as two separate variables. While that is the way it is fit in the model, it’s usually more informative to combine the effects of the two variables as a single effect. The `anova` command will produce a more traditional ANOVA table:

```{code-cell} r
anova(wine.new)
```

The summary display contained other useful information, so you shouldn’t hesitate to look at both.

Comparing these results to our previous regression, we can see that only one variable (`Color.intensity`) is still significant, and the effect of `Cultivar` is very significant. For this data set, it means that while we can use the chemical composition to help predict the `Alcohol` content of the wines, but that knowing the `Cultivar` will be more effective. Let’s look at a reduced model that uses only `Cultivar` and `Color.intensity` to see how it compares with the model containing the extra variables:

```{code-cell} r
wine.new1 = lm(Alcohol~Cultivar+Color.intensity,data=wine)
summary(wine.new1)
```

The adjusted R-squared for this model is better than that of the previous one, indicating that removing those extra variables didn’t seem to cause any problems. To formally test to see if there is a difference between the two models, we can use the `anova` function. When passed a single model object, `anova` prints an ANOVA table, but when it’s passed two model objects, it performs a test to compare the two models:

```{code-cell} r
anova(wine.new,wine.new1)
```

The test indicates that there’s no significant difference between the two models.

When all the independent variables in our model were categorical model (the `race`/`activity` example), the interactions between the categorical variables was one of the most interesting parts of the analysis. What does an interaction between a categorical variable and a continuous variable represent? Such an interaction can tell us if the slope of the continuous variable is different for the different levels of the categorical variable. In the current model, we can test to see if the slopes are different by adding the term `Cultivar:Color.intensity` to the model:

```{code-cell} r
:tag: remove-cell
wine.new2 = lm(Alcohol~Cultivar+Color.intensity+Cultivar:Color.intensity,data=wine)
```

```{code-cell} r
anova(wine.new2)
```

There doesn’t seem to be a significant interaction.

As another example, consider a data set with information about experience, gender, and wages. Experience is recorded as number of years on the job, and gender is recorded as 0 or 1. To see if the slope of the line relating experience to wages is different for the two genders, we can proceed as follows:

```{code-cell} r
wages = read.delim('wages.tab')
wages$gender = factor(wages$gender)
wages.aov = aov(wage ~ experience*gender,data=wages)
anova(wages.aov)
```

The significant probability value for `experience:gender` indicates that the effect of experience on wages is different depending on the gender of the employee. By performing two separate regressions, we can see the values for the slopes for the different genders:

```{code-cell} r
coef(lm(wage~experience,data=subset(wages,gender == 0)))
```

```{code-cell} r
coef(lm(wage~experience,data=subset(wages,gender == 1)))
```

This indicates that there is a small increase in wages as experience increases for gender == 0, but virtually no increase for gender == 1.

## Constructing Formulas

For the examples we’ve looked at, there weren’t so many terms in the model that it became tedious entering them by hand, but in models with many interactions it can quickly become a nuisance to have to enter every term into the model. When the terms are all main effects, you can often save typing by using a `data=` argument specifying a data set with just the variables you are interested in and using the period (`.`) as the right-hand side of the model, but that will not automatically generate interactions.

The `formula` function will accept a text string containing a formula, and convert it to a formula that can be passed to any of the modeling functions. While it doesn’t really make sense for the `wine` data, suppose we wanted to add `Cultivar` and all the interactions between `Cultivar` and the independent variables to our original regression model. The first step is to create a vector of the variables we want to work with. This can usually be done pretty easily using the `names` of the data frame we’re working with.

```{code-cell} r
vnames = names(wine)[c(3,5,10,11,13,14)]
```

For the main part of the model we need to join together these names with plus signs (`+`):

```{code-cell} r
main = paste(vnames,collapse=' + ')
```

The interactions can be created by pasting together `Cultivar` with each of the continuous variables, using a colon (`:`) as a separator, and then joining them together with plus signs:

```{code-cell} r
ints = paste(paste('Cultivar',vnames,sep=':'),collapse=" + ")
```

Finally, we put the dependent variable and `Cultivar` into the model, and paste everything together:

```{code-cell} r
mymodel = paste('Alcohol ~ Cultivar',main,ints,sep='+')
mymodel
```

To run this, we need to pass it to a modeling function through the `formula` function:

```{code-cell} r
wine.big = aov(formula(mymodel),data=wine)
anova(wine.big)
```

As expected there isn’t anything too startling. If we wanted to investigate, say, the `Cultivar:Proanthocyanins` interaction, we could look at a scatter plot using separate colors for the points and corresponding best regression lines for each `Cultivar`:

```{code-cell} r
:label: fig-intplot
:class: plot-below
plot(wine$Proanthocyanins,wine$Alcohol,col=c('red','blue','green')[wine$Cultivar])
abline(lm(Alcohol~Proanthocyanins,data=wine,subset=Cultivar==1),col='red')
abline(lm(Alcohol~Proanthocyanins,data=wine,subset=Cultivar==2),col='blue')
abline(lm(Alcohol~Proanthocyanins,data=wine,subset=Cultivar==3),col='green')
legend('topleft',legend=levels(wine$Cultivar),pch=1,col=c('red','blue','green'))
```

The plot appears below:

![](#fig-intplot)

## Alternatives for ANOVA

Not all data is suitable for ANOVA – in particular, if the variance varies dramatically between different groups, the assumption of equal variances is violated, and ANOVA results may not be valid. We’ve seen before that log transformations often help with ratios or percentages, but they may not always be effective.

As an example of a data set not suitable for ANOVA, consider the builtin data set `airquality` which has daily measurements of ozone and other quantities for a 153 day period. The question to be answered is whether or not the average level of ozone is the same over the five months sampled.

On the surface, this data seems suitable for ANOVA, so let’s examine the diagnostic plots that would result from performing the ANOVA:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:tag: remove-output
airquality$Month = factor(airquality$Month)
ozone.aov = aov(Ozone~Month,data=airquality)
plot(ozone.aov)
```

```{code-cell} r
:tag: remove-input
:label: fig-ozonediag
:class: plot-below
par(mfrow=c(2,2))
plot(ozone.aov)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

![](#fig-ozonediag)

There are deviations at both the low and high ends of the Q-Q plot, and some deviation from a constant in the Scale-Location plot. Will a log transformation help?

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:tag: remove-output
ozonel.aov = aov(log(Ozone)~Month,data=airquality)
plot(ozonel.aov)
```

```{code-cell} r
:tag: remove-input
:label: fig-ozoneldiag
:class: plot-below
par(mfrow=c(2,2))
plot(ozonel.aov)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

![](#fig-ozoneldiag)

In this case, the transformation didn’t really help.

It might be possible to find a more suitable transformation, but we can also use a statistical test that makes fewer assumptions about our data. One such test is the Kruskal-Wallis test. Basically, the test replaces the data with the ranks of the data, and performs an ANOVA on those ranks. It assumes that observations are independent from each other, but doesn’t demand equality of variance across the groups, or that the observations follow a normal distribution. The `kruskal.test` function in R performs the test, using the same formula interface as `aov`.

```{code-cell} r
ozone.kruskal = kruskal.test(Ozone~Month,data=airquality)
ozone.kruskal
```

All that’s reported is the significance level for the test, which tells us that the differences between the Ozone levels for different months is very significant. To see where the differences come from, we can use the `kruskalmc` function in the strangely-named `pgirmess` package. Unfortunately this function doesn’t use the model interface – you simply provide the response variable and the (factor) grouping variable.

```{code-cell} r
library(pgirmess)
kruskalmc(airquality$Ozone,airquality$Month)
```

Studying these results shows that months 6,7, and 8 are very similar, but different from months 5 and 9.

:::{note} Editor's note
This describes the output of an older version of `kruskalmc`, which ranked the missing ozone values
as if they were the highest. June (month 6) has 21 of them. The current version leaves them out.
In the results above, months 7 and 8 differ from months 5 and 9, but month 6 does not differ
significantly from any other month.
:::

To understand why this data is not suitable for ANOVA, we can look at boxplots of the Ozone levels for each month:

```{code-cell} r
:label: fig-ozonebox
:class: plot-below
boxplot(with(airquality,split(Ozone,Month)))
```

![](#fig-ozonebox)

The variances are clearly not equal across months, and the lack of symmetry for months 5 and 6 brings the normal assumption into doubt.
