---
title: Graphics
kernelspec:
  name: ir
  display_name: R
---

```{code-cell} r
:tag: remove-cell
setwd('data')
```

## More on Plotting

We’ve seen the usage of some basic graphics functions in previous lectures, but there are still a few points that should be covered before we study more advanced graphics commands. One issue has to do with multiple lines on a plot. In addition to the high-level `plot` command, R provides the `points` and `lines` functions, which can add new data to a plot. Consider the nationwide Community Health Data, available at the website <http://communityhealth.hhs.gov>. The data is available in a zip file, which contains a number of CSV files containing information recorded for each county in the USA. One such file, containing information about various risk factors and access to health care in the counties can be found on the class website:<http://www.stat.berkeley.edu/classes/s133/data/RISKFACTORSANDACCESSTOCARE.csv>. First, we’ll read in the data, and look at the first few records:

```{code-cell} r
risk = read.csv('RISKFACTORSANDACCESSTOCARE.csv')
head(risk)
```

It’s clear that the value `-1111.1` is being used for missing values, and we’ll need to fix that before we work with the data:

```{code-cell} r
risk[risk == -1111.1] = NA
```

Suppose we want to investigate the relationship between Diabetes and Smoking in each of the counties in California. We could create a data set with only California using the `subset` command, and then plot the two variables of interest:

```{code-cell} r
:label: fig-cadiasmoke
:class: plot-below
risk.ca = subset(risk, CHSI_State_Name == 'California')
plot(risk.ca$Smoker,risk.ca$Diabetes)
```

Here’s what the plot looks like:

![](#fig-cadiasmoke)

Now let’s say that we wanted to examine the relationship between smoking and diabetes for some other state, say Alabama. We can extract the Alabama data using subset, and then use the `points` command to add that data to the existing plot. (Unlike `plot`, `points` doesn’t produce a new plot, it adds to the currently active plot.)

```{code-cell} r
:label: fig-ca-aldiasmoke
:class: plot-below
risk.al = subset(risk, CHSI_State_Name == 'Alabama')
plot(risk.ca$Smoker,risk.ca$Diabetes)
points(risk.al$Smoker,risk.al$Diabetes,col='red')
```

The plot now looks like this:

![](#fig-ca-aldiasmoke)

Clearly there’s a problem: some of the Alabama points are off the scale. This demonstrates that when you wish to plot multiple sets of points on the same graph that you have to make sure that the axes are big enough to accomodate all of the data. One very easy way to do this is to call the `plot` function with the minimums and maximums of all the data using `type='n'` as one of the arguments. This tells R to set up the axes, but not to actually plot anything. So a better way to plot the two sets of points would be as follows:

```{code-cell} r
:label: fig-ca-alfinal
:class: plot-below
plot(range(c(risk.ca$Smoker,risk.al$Smoker),na.rm=TRUE),
     range(c(risk.ca$Diabetes,risk.al$Diabetes),na.rm=TRUE),
     type='n',xlab='Smoking Rate',ylab='Diabetes Rate')
points(risk.ca$Smoker,risk.ca$Diabetes)
points(risk.al$Smoker,risk.al$Diabetes,col='red')
legend('topright',c('California','Alabama'),col=c('black','red'),pch=1)
title('Diabetes Rate vs. Smoking by County')
```

The completed plot looks like this:

![](#fig-ca-alfinal)

To add a line to a plot, the `lines` function can be used in place of the `points` function. The built-in data set `Puromycin` provides data on concentration and reaction rate of Puromycin on two types of cells, treated and untreated. You can learn more about R’s builtin data sets by using the `data()` function, and then using the usual help facility within R. Since this is a small data set (only 23 rows), we can examine it directly:

```{code-cell} r
Puromycin
```

Since there are two observations at each concentration, we can use the `aggregate` function to calculate the mean before plotting the data:

```{code-cell} r
Puro = aggregate(list(rate=Puromycin$rate),list(conc=Puromycin$conc,state=Puromycin$state),mean)
```

By putting the `rate` variable in a named list, I insure that the column with the mean will be called “`rate`”. Alternatively, I could rename the column later:

```{code-cell} r
Puro = aggregate(Puromycin$rate,list(conc=Puromycin$conc,state=Puromycin$state),mean)
names(Puro)[3] = 'rate'
```

Now we can create two data frames, one for the treated cells, and one for the untreated ones:

```{code-cell} r
Puro.treated = subset(Puro,state=='treated')
Puro.untreated = subset(Puro,state=='untreated')
```

Examination of the data shows that the rate for the treated cells are higher than the untreated cells. Thus, instead of creating an empty plot as in the previous example, I’ll just plot the line for the treated cells first:

```{code-cell} r
:label: fig-puro
:class: plot-below
plot(Puro.treated$conc,Puro.treated$rate,xlab='Conc',ylab='Rate',main='Rate vs. Concentration for Puromycin',type='l')
lines(Puro.untreated$conc,Puro.untreated$rate,col='blue')
legend('bottomright',c('Treated','Untreated'),col=c('black','blue'),lty=1)
```

The plot appears below:

![](#fig-puro)

## Multiple Plots on a Page

The `mfrow` or `mfcol` arguments to the `par` function allow you to divide the plotting page into a grid, to accomodate multiple plots on a single page. The layout of the plot is determined by a vector of length 2, specifying the number of rows and columns in the grid. The difference between `mfrow` and `mfcol` concerns the order in which the plots are drawn. When using `mfrow`, plots are drawn across the rows, while `mfcol` draws the plot down the columns.

As an example, consider the builtin `airquality` data set, which contains various air quality measures for a five month period in New York. We can get an idea of what the data is like by using the `summary` function:

```{code-cell} r
summary(airquality)
```

Suppose we want to plot histograms of each of the first four variables, side by side with a plot of the variable over time. The first step is to convert the `Month` and `Date` variables into R `Date` variables:

:::{note} Editor's note
The variables are named `Month` and `Day`.
:::

```{code-cell} r
airquality$date = as.Date(ISOdate(1973,airquality$Month,airquality$Day))
```

Rather than typing in the plotting commans repeatedly, we can write a function to make the plots for each variable:

```{code-cell} r
twoplot = function(var){
  plot(density(airquality[,var],na.rm=TRUE),main=paste('Density of',var))
  plot(airquality$date,airquality[,var],type='l',main=paste(var,'vs. time'),ylab=var)
}
```

Since we’ll be plotting the first four variables, we’ll want a 4x2 grid, and we’ll want to plot by rows. Thus, we issue the following command:

```{code-cell} r
par(mfrow=c(4,2))
```

We can use sapply to call our `twoplot` function for each of the variables:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 7, repr.plot.height = 9)
pdf.options(width = 7, height = 9)
```

```{code-cell} r
:tag: remove-output
par(mfrow=c(4,2))
sapply(names(airquality)[1:4],twoplot)
```

```{code-cell} r
:tag: remove-input
:label: fig-airq
:class: plot-below
par(mfrow=c(4,2))
invisible(sapply(names(airquality)[1:4],twoplot))
```

Here’s the plot:

![](#fig-airq)

As can be seen, the default for multiple plots leaves quite a bit of space between the plots. The graphics parameter that controls this is called `mar`. The value that determines the spacing is a vector of length 4, with the number of lines of space on the bottom, left, top, and right of the plots. We can find the current value of graphics parameters by passing the name of the parameter to `par`:

```{code-cell} r
par('mar')
```

Let’s remove one line from each of the top and bottom, and replot the series of graphs:

```{code-cell} r
:tag: remove-output
par(mar=c(4.1,4.1,3.1,2.1),mfrow=c(4,2))
sapply(names(airquality)[1:4],twoplot)
```

```{code-cell} r
:tag: remove-input
:label: fig-airq1
:class: plot-below
par(mar=c(4.1,4.1,3.1,2.1),mfrow=c(4,2))
invisible(sapply(names(airquality)[1:4],twoplot))
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

The plot is shown below:

![](#fig-airq1)

After plotting multiple plots, you can restore R’s normal behaviour of plotting each plot on a separate page by resetting `mfrow` as follows:

```{code-cell} r
par(mfrow=c(1,1))
```

## More on Barplots

We briefly looked at barplots when we examined the day of the week on which popular movies opened. You may recall that we passed the result of a call from the `table` function to `barplot`. This idea can be extended to create side-by-side or stacked barplots. As an alternative to using `table`, we can produce a matrix with the values we wish to plot. By providing `dimnames` for this matrix, `barplot` will be able to appropriately label the plot.

Once again consider the `risk` data set we used earlier. To simplify the plot, the different states in the data set can be grouped into regions, using the built-in `state.name` and `state.region` objects:

```{code-cell} r
risk = merge(risk,data.frame(state=state.name,region=state.region),
       by.x='CHSI_State_Name',by.y='state')
```

Suppose we’re interested in comparing the average smoking, diabetes, and obesity rates for the different regions. First, we use the `aggregate` function to find the averages of the variables, broken down by regions:

```{code-cell} r
mns = aggregate(risk[,c('Smoker','Diabetes','Obesity')],risk['region'],
                mean,na.rm=TRUE)
mns
```

If we try to pass this data frame to `barplot`, we’ll get an error, since `barplot` needs a matrix. In addition, the column that identifies the different groups (in this case `region`), needs to be part of the row names, not a variable in the data frame itself. These two steps create the row names, and eliminate the `region` column from the data frame:

```{code-cell} r
row.names(mns) = mns$region
mns$region = NULL
```

If we were to use the following statement to create the barplot:

```{code-cell} r
barplot(as.matrix(mns))
```

we’d find that the bars were representing the variables, not the regions. To fix this, we simply pass the transpose of the matrix to `barplot`:

```{code-cell} r
:label: fig-bplot1
:class: plot-below
barplot(t(as.matrix(mns)))
```

Here’s what the plot looks like:

![](#fig-bplot1)

This is known as a stacked barplot, and while it’s useful for some kinds of data, I don’t find it appropriate for this type of data. By passing the `beside=TRUE` argument to `barplot`, we can produce a side-by-side barchart, which I find more useful. The `legend=TRUE` argument helps to identify the bars:

```{code-cell} r
:label: fig-bplot2
:class: plot-below
barplot(t(as.matrix(mns)),beside=TRUE,legend=TRUE)
```

Here’s the result:

![](#fig-bplot2)

## Mapping

We’ve looked at some data about different countries around the world, but so far we haven’t taken advantage of the fact that the data has a geographic origin (other than trying to see if relationships were different among different continents by using color to represent continent in scatterplots.) The R library `maps` gives us the ability to use different colors to represent values of variables on actual maps of the world or the United States. A current concern in the United States has to do with the number of people without health insurance. Since this continues to be of great concern, it would be interesting to see if there are geographic patterns to the rate of ininsured adults in the different states.

The data for this example comes from the `swivel.com` website, and can be downloaded from the class website from <http://www.stat.berkeley.edu/classes/s133/data/insurance.csv>.

```{code-cell} r
library(maps)
ins = read.csv('insurance.csv',
stringsAsFactors=FALSE)
head(ins)
```

The first step in preparing a map (after loading the `maps` library) is determining a variable to use to provide color to the different regions. In this case we’ll use the `Uninsured` variable. Our goal will be to break the data up into four groups, based on the value of the `Uninsured` variable, and then to color in each state in the map using a color based on the groups.

To create the four groups based on values of `Uninsured`, we can use the `cut` function. If we pass `cut` a variable and a number of groups, it will divide the range of the variable by that number, and assign each variable to one of the groups. Depending on how the variable is distributed, there may be more observations in one group than the other. Alternatively, we can provide `cut` with a `breaks=` argument, giving one more value than the number of groups we want, and it will assign the values to groups based on the ranges that the breaks define. Thus, if different values of the variable being used to determine the ranges have special meanings, the grouping can be customized using this argument. A final alternative is to guarantee nearly equal-sized groups by using quantiles of the variable in question as the breaks. The `include.lowest=TRUE` argument should be included to make sure that the smallest value gets properly classified. To create four equal-sized groups for the `Uninsured` variable, we could use the following call to `cut`:

```{code-cell} r
ugroups = cut(ins$Uninsured,quantile(ins$Uninsured,(0:4)/4),include.lowest=TRUE)
head(ugroups)
```

Notice that `cut` produces a factor by default; to suppress this, use the `labels=FALSE` argument. The factor, since it contains information about the actual values, will turn out to be quite useful.

The `maps` library provides three databases: `"world"`, `"state"`, and `"county"`. For each identifier in the database, there is information on what polygons need to be drawn to create an outline of the area in question. For example, the entry identified by `california` in the `state` database would contain the information about California’s borders in the form of polygon coordinates which the `polygon` function will draw when we ask for a map of California. While the help page for the `map` function implies that we can pass a vector of region names and colors directly to map, things are complicated by the fact that some states can’t be plotted by a single polygon, and `map` gets confused about the proper colors to use when it needs to draw more than one polygon for a state.

One way around the problem is to create multiple entries in a vector of colors for those states that have more than one polygon. To do this, we need to look at the region names stored inside the database. We can get a vector of region names by calling `map` with the `names=TRUE` and `plot=FALSE` arguments:

```{code-cell} r
map.names = map('state',names=TRUE,plot=FALSE)
```

The regions which represent multiple polygons for a single state will always contain semicolons:

:::{note} Editor's note
The regions are marked by a colon (`:`), not a semicolon, as the code and output below show.
:::

```{code-cell} r
grep(':',map.names,value=TRUE)
```

To properly connect our data with these region names, we first create a vector of state names corresponding to the regions in the data base:

```{code-cell} r
map.states = sub('^([^:]*):.*','\\1',map.names)
```

Now we can use the `match` function to see which observations in the `ins` dataframe correspond to the regions in the database. Since the database uses all lower case, I’ll use the `tolower` function to convert the state names in the `ins` data frame to lower case:

```{code-cell} r
which.state = match(map.states,tolower(ins$State))
```

Now that we know how the state names line up with the region names, we can create a vector of colors to properly create our map:

```{code-cell} r
mycolors = c('gray','white','pink','red')
thecolors = mycolors[ugroups[which.state]]
```

This process is complicated enough that it might be worth making a function to give us the proper vector of groupings. Here’s such a function, created by putting together the steps we just followed:

```{code-cell} r
mapgroups = function(db,myregions,mygroups,tolower=TRUE){
    map.names = map(db,names=TRUE,plot=FALSE)
    map.regions = gsub('^([^:]*):.*$','\\1',map.names)
    if(tolower)myregions = tolower(myregions)
    which.region = match(map.regions,myregions)
    mygroups[which.region]
}
```

(I’ve included the `tolower=` argument because not all the map databases use lower case.) Using this function (or the step-by-step approach that led to it), we can now make our plot:

```{code-cell} r
mycolors = c('gray','white','pink','red')
thecolors = mycolors[mapgroups('state',ins$State,ugroups)]
map('state',col=thecolors,fill=TRUE)
```

Plots like this should always have a legend:

```{code-cell} r
:label: fig-ins
:class: plot-below
map('state',col=thecolors,fill=TRUE)
title('Uninsured Rates by State')
legend('bottomleft',legend=levels(ugroups),fill=mycolors,cex=.8)
```

The map is pictured below.

![](#fig-ins)

There are a variety of functions in R which will help us choose colors that will be useful for plotting. Some of the functions you might want to investigate include `rainbow`, `heat.colors`, `topo.colors`, as well as the `color.gradient` function in the `plotrix` library, the `colorpanel` function in the `gplots` library. and the functions in the `RColorBrewer` library. Let’s look at another example, also from `swivel.com`, concerning rates of childhood obesity. A copy of the dataset is available on the class website.

```{code-cell} r
obesity = read.csv('obesity.csv')
```

Before preceding, it turns out that the state names in this data set have some embedded blanks:

```{code-cell} r
head(as.character(obesity$State))
```

Left uncorrected, this would make our `mapgroups` function fail to find any matching states in the map data base, and when we plot the map, there would be no colors. If you think you’re doing everything right, but there are no colors on the map, check to make sure that the state names are correct.

Naturally fixing something like this is not a problem:

```{code-cell} r
obesity$State = gsub('^ +','',obesity$State)
obesity$State = gsub(' +$','',obesity$State)
```

Now we can proceed with producing the map. We’ll use the `Childhood.Obesity.Rate` variable for the example, and a color scheme generated by the `heat.colors` function:

```{code-cell} r
:label: fig-obes
:class: plot-below
mycolors = rev(heat.colors(4))
ogroups = cut(obesity$Childhood.Obesity.Rate,
     quantile(obesity$Childhood.Obesity.Rate,(0:4)/4),include.lowest=TRUE)
thecolors = mycolors[mapgroups('state',obesity$State,ogroups)]
map('state',col=thecolors,fill=TRUE)
title('Childhood Obesity Rates by State')
legend('bottomleft',legend=levels(ogroups),fill=mycolors,cex=.8)
```

The map appears below:

![](#fig-obes)

As an example of using the county maps, we can use another one of the Community Health data sets, this one concerned with demographics. It’s located at\
<http://www.stat.berkeley.edu/classes/s133/data/DEMOGRAPHICS.csv>. The first step is to read the data into R. We’ll concentrate on the variable `Hispanic`, which gives the percentage of Hispanics in each county.

```{code-cell} r
demo = read.csv('DEMOGRAPHICS.csv')
summary(demo$Hispanic)
```

Next we need to see how the county names are stored in the county map database:

```{code-cell} r
nms = map('county',names=TRUE,plot=FALSE)
head(nms)
```

We need to combine the state and county information in our data set so that it matches up with the format used in the database. We could either call `tolower` now, or leave it to our `mapgroups` function:

```{code-cell} r
head(subset(demo,select=c(CHSI_State_Name,CHSI_County_Name)))
```

```{code-cell} r
thecounties = paste(demo$CHSI_State_Name,demo$CHSI_County_Name,sep=',')
```

Based on the summary information above, we can cut the `Hispanic` variable at 1,2,5, and 10. Then we can create a pallete of blues using the `brewer.pal` function from the `RColorBrewer` package.

```{code-cell} r
hgroups = cut(demo$Hispanic,c(0,1,2,5,10,100))
table(hgroups)
```

```{code-cell} r
:label: fig-phisp
:class: plot-below
library(RColorBrewer)
mycolors = brewer.pal(5,'Blues')
thecolors = mycolors[mapgroups('county',thecounties,hgroups)]
map('county',col=thecolors,fill=TRUE)
legend('bottomleft',levels(hgroups),fill=mycolors,cex=.8)
title('Percent Hispanic by County')
```

The `cex=.8` argument reduces the text size to 80% of the default size, to prevent the legend from running into the map. The map looks like this:

![](#fig-phisp)

In previous examples, we created equal sized groups using the `quantile` function. Let’s see if it will make a difference for this example:

```{code-cell} r
hgroups1 = cut(demo$Hispanic,quantile(demo$Hispanic,(0:5)/5))
table(hgroups1)
```

The rest of the steps are the same as before:

```{code-cell} r
:label: fig-phisp1
:class: plot-below
mycolors = brewer.pal(5,'Blues')
thecolors = mycolors[mapgroups('county',thecounties,hgroups1)]
map('county',col=thecolors,fill=TRUE)
legend('bottomleft',levels(hgroups1),fill=mycolors,cex=.8)
title('Percent Hispanic by County')
```

The plot, which is very similar to the previous plot, appears below:

![](#fig-phisp1)

As a final example of working with maps, let’s revisit the world data set that we’ve used in other examples. Suppose we want to create a map showing literacy rates around the world. First we need to decide on a grouping. The `summary` function is useful in helping us decide:

```{code-cell} r
world = read.csv('world2.txt',
na.strings='.',comment='#')
summary(world$literacy)
```

Let’s create four levels: less than 50%, 50-70%, 70-95% and \>95%. We can use cut to create these levels and label them at the same time:

```{code-cell} r
litgroups = cut(world$literacy,breaks=c(0,50,70,95,100),include.lowest=TRUE,
   labels=c('<50%','50-70%','70-95%','>95%'))
```

We can use the `mapgroups` function to come up with the correct colors, noticing that the region names in the `world` database are not in lower case:

```{code-cell} r
:label: fig-worldlit
:class: plot-below
mycolors = topo.colors(4)
litcolors = mycolors[mapgroups('world',world$country,litgroups,tolower=FALSE)]
map('world',col=litcolors,fill=TRUE)
title('World Literacy Rates')
legend('left',legend=levels(litgroups),fill=mycolors,cex=.9)
```

The map appears below

![](#fig-worldlit)

An alternative which is useful when you only want to use part of a database is to eliminate missing values from the vector of colors and the corresponding regions from the full list of regions, and pass those vectors directly to `map`. Applying this idea to the previous example, we could have gotten the same plot with statements like this:

```{code-cell} r
omit = is.na(litcolors)
useregions = map('world',names=TRUE,plot=FALSE)[!omit]
map('world',regions=useregions,col=litcolors[!omit],fill=TRUE)
```

## The Lattice Plotting Library

The graphics we’ve been using up until now are sometimes known as “traditional” graphics in the R community, because they are the basic graphics components that have been part of the S language since its inception. To review, this refers to the high-level functions like `plot`, `hist`, `barplot`, `plot`, `pairs`, and `boxplot`, the low-level functions like `points`, `lines`, and `legend`, and the graphics parameter system accessed through the `par` function. There’s another entire set of graphics tools available through the `lattice` library. Originally developed as the trellis library, the implementation in R is known as `lattice`, although the name “trellis” persists in some functions and documentation. All of the functions in the `lattice` library use the formula interface that we’ve seen in classification and modeling functions instead of the usual list of x and y values. Along with other useful features unique to each function, all of the `lattice` functions accept a `data=` argument, making it convenient to work with dataframes; by specifying the data frame name via this argument, you can refer to the variables in the data frame without the data frame name. They also accept a `subset=` argument, similar to the second argument to the `subset` function, to allow selection of only certain cases when you are creating a plot. Finally, the `lattice` plotting functions can produce what are known as conditioning plots. In a conditioning plot, several graphs, all with common scaling, are presented in a single display. Each of the individual plots is constructed using observations that have a particular value of a variable (known as the conditioning variable), allowing complex relationships to be viewed more easily. To illustrate the idea, let’s revisit the income versus literacy graph that we looked at when we first started studying graphics. The `lattice` equivalent of the traditional `plot` command is `xyplot`. This function accepts a plotting formula, and has some nice convenience functions not available in the regular `plot` command. For example, the `groups=` argument allows specifying a grouping variable; observations with different levels of this variable will be plotted with different colors. The argument`auto.key=TRUE` automatically shows which colors represent which groups. So we could create our graph with the single statement:

```{code-cell} r
:label: fig-tlitinc
:class: plot-below
library(lattice)
world = read.csv('world2.txt',
    comment='#',na.strings='.')
xyplot(income ~ literacy,data=world,groups=cont,auto.key=TRUE,
    main='Income vs. Literacy')
```

The plot is shown below.

![](#fig-tlitinc)

One simple change we could make is to display the legend (created by `auto.key=TRUE`) in 3 columns. This can be acheived by changing the value of `auto.key` to `auto.key=list(columns=3)`. Many of the parameters to lattice functions can be changed by passing a list of named parameters. Here’s the updated call to lattice, and the result:

```{code-cell} r
:label: fig-tlitinc1
:class: plot-below
xyplot(income ~ literacy,data=world,groups=cont,auto.key=list(columns=3))
```

![](#fig-tlitinc1)

If you wish to finetune the appearance of lattice plots, you can modify most aspects of lattice plots through the command `trellis.par.set`, and you can display the current values of options with the command `trellis.par.get`. To explore possible modifications of the trellis (lattice) environment, take a look at the output from

```{code-cell} r
names(trellis.par.get())
```

Any of the listed parameters can be changed through the `trellis.par.set()` command.

To illustrate the idea of a conditioning plot, let’s create a scatter plot like the previous one, but, instead of using color to distinguish among the continents, we’ll use the continent as a conditioning variable, resulting in a separate scatter plot for each continent. To use a conditioning variable in any of the `lattice` commands, follow the formula with a vertical bar (`|`) and the name of the conditioning variable. To get `xyplot` to display the value of the conditioning variable, it helps if it’s a factor:

```{code-cell} r
:label: fig-clitinc
:class: plot-below
world$cont = factor(world$cont)
xyplot(income ~ literacy | cont,data=world)
```

The plot is shown below:

![](#fig-clitinc)

## Customizing the Panel Function

One of the basic concepts of lattice plots is the idea of a panel. Each separate graph that is displayed in a multi-plot lattice graph is known as a panel, and for each of the basic types of lattice plots, there’s a function called `panel.plottype`, where `plottype` is the type of plot in question. For example, the function that actually produces the individual plots for `xyplot` is called `panel.xyplot`. To do something special inside the panels, you can pass your own panel function to the lattice plotting routines using the `panel=` argument. Generally, the first thing such a function would do is to call the default panel plotting routine; then additional operations can be performed with functions like `panel.points`, `panel.lines`, `panel.text`. (See the help page for `panel.functions` to see some other possibilities.) For example, in the income versus literacy plot, we might want to show the best regression line that goes through the points for each continent, using the `panel.lmline` function. Here’s how we could construct and call a custom panel function:

```{code-cell} r
:label: fig-pinclit
:class: plot-below
mypanel = function(x,y,...){
  panel.xyplot(x,y,...)
  panel.lmline(x,y)
}
xyplot(income ~ literacy | cont,data=world,panel=mypanel)
```

The plot is shown below.

![](#fig-pinclit)

As another example, consider again the Community Health Data risk and access to care data set. We want to see if there is a relationship between the number of physicians in a state, and the rate of Diabetes in that state. We’ll read it in as before, aggregate it, and merge it with the state regions.

```{code-cell} r
risk = read.csv('RISKFACTORSANDACCESSTOCARE.csv')
risk[risk==-1111.1] = NA
avgs = aggregate(risk[,c('Diabetes','Prim_Care_Phys_Rate')],risk['CHSI_State_Name'],mean,na.rm=TRUE)
```

```{code-cell} r
avgs = merge(avgs,data.frame(state.name,region=state.region),by.x='CHSI_State_Name',by.y=1)
```

Notice that I used the variable number instead of the name in the call to `merge`. Let’s first use color to represent the different regions.

```{code-cell} r
:label: fig-xydiab
:class: plot-below
xyplot(Diabetes~Prim_Care_Phys_Rate,groups=region,data=avgs,auto.key=TRUE,
    main='Diabetes vs. Physician Rate by Region')
```

Here’s the plot:

![](#fig-xydiab)

Alternatively, we could place each region in a separate panel, and display the best fit regression line:

```{code-cell} r
:label: fig-xydiab1
:class: plot-below
mypanel = function(x,y,...){
  panel.xyplot(x,y,...)
  panel.lmline(x,y)
}
xyplot(Diabetes~Prim_Care_Phys_Rate|region,data=avgs,
     main='Diabetes vs. Physician Rate by Region',panel=mypanel)
```

The plot appears below:

![](#fig-xydiab1)

By default, the lattice functions display their panels from bottom to top and left to right, similar to the way points are drawn on a scatterplot. If you’d like the plots to be displaying going from top to bottom, use the `as.table=TRUE` argument to any of the lattice plotting functions.

The lattice library is actually flexible enough to produce separate plots for each state:

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 8, repr.plot.height = 8)
pdf.options(width = 8, height = 8)
```

```{code-cell} r
:label: fig-diastate
:class: plot-below
xyplot(Diabetes~Prim_Care_Phys_Rate|CHSI_State_Name,data=risk,
       main='Diabetes vs. Physician Rate by Region')
```

![](#fig-diastate)

Looking at the plot, we should make some elements of the plot smaller, namely the titles on the strips and the points themselves:

```{code-cell} r
:label: fig-diastate1
:class: plot-below
xyplot(Diabetes~Prim_Care_Phys_Rate|CHSI_State_Name,data=risk,
  main='Diabetes vs. Physician Rate by Region',cex=.5,
  par.strip.text=list(cex=.6))
```

This results in the following plot:

![](#fig-diastate1)

Finally, let’s suppose that we want to break up the plots into two pages, each with 25 plots in a 5x5 arrangement. To get exactly 50 states, we’ll use the `subset=` argument of the lattice functions to remove Alaska (for which there’s no data), and the `layout=` argument to arrange the plots the way we want, and the `page=` argument to call a function at the end of each page:

```{code-cell} r
:tag: remove-cell
# a build has nobody to press Enter between pages
readline = function(prompt='') invisible('')
```

```{code-cell} r
xyplot(Diabetes~Prim_Care_Phys_Rate|CHSI_State_Name,data=risk,
     main='Diabetes vs. Physician Rate by Region',
     subset=CHSI_State_Name != 'Alaska',
     layout=c(5,5,2),page=readline)
```

```{code-cell} r
:tag: remove-cell
rm(readline)
```

```{code-cell} r
:tag: remove-cell
options(repr.plot.width = 6, repr.plot.height = 5)
pdf.options(width = 6, height = 5)
```

You can run this example to see the two pages.

Now that we’ve seen some of the basics of how the lattice library routines work, we’ll take a look at some of the functions that are available. Remember that there are usually similar alternatives available among the traditional graphics functions, so you can think of these as additional choices that are available, and not necessarily the only possibility for producing a particular type of plot.

## Univariate Displays

Univariate displays are plots that are concerned with the distribution of a single variable, possibly comparing the distribution among several subsamples of the data. They are especially useful when you are first getting acquainted with a data set, since you may be able to identify outliers or other problems that could get masked by more complex displays or analyses.

### `dotplot`

A simple but surprisingly useful display for small to moderate amounts of univariate data is the dotplot. Each observation’s value for a variable is plotted as a dot along a line that spans the range of the variable’s value. In the usual case, there will be several such lines, one for each level of a grouping variable, making it very easy to spot differences in the variable’s distribution for different groups.

To illustrate, we’ll use a a data set from a wine recognition experiment where a number of chemical and other measurements were taken on wines from three cultivars. The data is available at <http://www.stat.berkeley.edu/classes/s133/data/wine.data>; information about the variables is at <http://www.stat.berkeley.edu/classes/s133/data/wine.names> Suppose we are interested in comparing the alcohol level of wines from the three different cultivars:

```{code-cell} r
:label: fig-dpalc
:class: plot-below
wine = read.csv('wine.data',header=FALSE)
names(wine) = c("Cultivar", "Alcohol", "Malic.acid", "Ash", "Alkalinity.ash",
                "Magnesium", "Phenols", "Flavanoids", "NF.phenols", "Proanthocyanins",
                "Color.intensity","Hue","OD.Ratio","Proline")
wine$Cultivar = factor(wine$Cultivar)
dotplot(Cultivar~Alcohol,data=wine,ylab='Cultivar')
```

The plot is shown below.

![](#fig-dpalc)

### `bwplot`

The `bwplot` produces box/whisker plots. Unfortunately, notched boxplots are not currently available using `bwplot`. To create a box/whisker plot of Alcohol for the three cultivars, we can use the same formula we passed to `dotplot`:

:::{note} Editor's note
Current versions of lattice can draw them: add `notch=TRUE` to the call to `bwplot`.
:::

```{code-cell} r
:label: fig-bwalc
:class: plot-below
bwplot(Alcohol~Cultivar,data=wine,xlab='Cultivar',ylab='Alcohol')
```

The plot is shown below.

![](#fig-bwalc)

For both `dotplot` and `bwplot`, if you switch the roles of the variables in the formula, the orientation of the plot will change. In other words, the lines in the dotplot will be displayed vertically instead of horizontally, and the boxplots will be displayed horizontally instead of vertically.

As a second example, consider the literacy rates for the different continents in the world data set. We can compare these rates using the following command:

```{code-cell} r
:label: fig-bwlit
:class: plot-below
bwplot(literacy~cont,data=world,main='Literacy Rates by Continent')
```

The plot is shown below

![](#fig-bwlit)

### `densityplot`

As its name implies, this function produces smoothed plots of densities, similar to passing a call to the `density` function to the `plot` function. To compare multiple groups, it’s best to create a conditioning plot:

```{code-cell} r
:label: fig-denalc
:class: plot-below
densityplot(~Alcohol|Cultivar,data=wine)
```

Notice that, for plots like this, the formula doesn’t have a left hand side. The plot is shown below:

![](#fig-denalc)

As another example of a custom panel function, suppose we wanted to eliminate the points that are plotted near the x-axis and replace them with what is known as a rug - a set of tickmarks pointing up from the x-axis that show where the observations were. In practice, many people simply define panel functions like this on the fly. After consulting the help pages for `panel.densityplot` and `panel.rug`, we could replace the points with a rug as follows:

```{code-cell} r
:label: fig-rdpalc
:class: plot-below
densityplot(~Alcohol|Cultivar,data=wine,panel=function(x,...){
                             panel.densityplot(x,plot.points=FALSE)
                             panel.rug(x=x)
                             })
```

Of course, if you find it easier or more convenient to define a custom panel function separate from the call to the plotting function, you can use that method. Here’s the result:

![](#fig-rdpalc)

## `barchart`

A bar chart is like a histogram for categorical data. The `barchart` function expects its input data frame to already have the numbers of observations for each grouping tabulated. For the simplest case of a single variable with no conditioning variable, you can use a call to `table` on the right hand side of the tilda to produce a vertical bar chart:

```{code-cell} r
:label: fig-cbar
:class: plot-below
barchart(~table(cont),data=world)
```

The plot is shown below.

![](#fig-cbar)

For more complex barcharts, a data frame containing the counts to be plotted needs to be constructed. This can be done easily using the `table` in conjunction with `as.data.frame`. To illustrate, we’ll return to the movies data set which has the release dates and box office receipts for some of the all-time most popular movies. Suppose we want to see if the distribution of the day of the week the movies opened on has changed over time. First, we’ll read the data and create a grouping variable for different time periods:

```{code-cell} r
:label: fig-mbar
:class: plot-below
movies = read.delim('movies.txt',as.is=TRUE,sep='|')
movies$box = as.numeric(sub('\\$','',movies$box))
movies$date = as.Date(movies$date,'%B %d, %Y')
movies$year = as.numeric(format(movies$date,'%Y'))
movies$weekday = factor(weekdays(movies$date),
       levels=c('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'))
movies$yrgrp = cut(movies$year,c(1936,1980,1985,1990,1995,2000,2006,2011),
       labels=c('1937-1979','1980-1984','1985-1990','1991-1995','1996-2000','2001-2006','2007-2010'))
counts = as.data.frame(table(yrgrp=movies$yrgrp,weekday=movies$weekday))
barchart(Freq~weekday|yrgrp,data=counts,scales=list(x=list(rot=90)),as.table=TRUE)
```

The plot is shown below.

![](#fig-mbar)

:::{note} Editor's note
Two of the labels do not match the cut points in the code: movies from 1980 are counted under “1937-1979”, and movies from 1985 under “1980-1984”.
:::

If the roles of `Freq` and `weekday` were reversed in the previous call to `barchart`, the bars would be drawn horizontally instead of vertically.

## 3-D Plots: `cloud`

The three-dimensional analog of the two-dimensional `xyplot` in the lattice library is `cloud`. By using a conditioning variable, `cloud` can allow us to consider the relationship of four variables at once. To illustrate, here’s conditioning plot showing the relationship among four variables from the `wine` data frame:

```{code-cell} r
:label: fig-cloud
:class: plot-below
cloud(Alcohol ~ Color.intensity + Malic.acid|cut(Hue,4),data=wine)
```

The plot is shown below:

![](#fig-cloud)

One important point about lattice graphics is that they operate slightly differently from R’s traditional graphics. When you type a lattice command at the top level R session, it’s R’s automatic printing that actually displays the plot. So if you’re calling a lattice function in a function or source file, you’ll need to surround the call with a call to the `print` function, or store the result of the lattice plot in a variable, and print that variable.
