library(tseries)
library(imputeTS)
library(ismev)
library(evir)
library(fitdistrplus)

#
# Demo 1: Distributions
#
# Pareto
qPareto <- function(p, xmin, alpha) {xmin*(1-p)^(-1/alpha)}
rPareto <- function(n, xmin, alpha) {qPareto(runif(n), xmin, alpha)}
s <- rPareto(100,1000,1)
plot(rPareto(100,1000,1))

# Other heavy tailed distributions (T, Lognormal, Exponential)
x <- 1:100*0.1
plot(x,pnorm(x,sd=1))
lines(x,pt(x,df=100))

# Lognormal from moments
muln <- function(m,s){log(m^2/sqrt(s^2+m^2))}
siln <- function(m,s){sqrt(log(s^2/m^2+1))}
pln <- function(x,m,s){plnorm(x,meanlog=muln(m,s),sdlog=siln(m,s))}
plot(x,pnorm(x,mean=1,sd=1))
lines(x,pln(x,m=1,s=1),col='blue')

## Comparison heavy tailed (T, Lognormal, Exponential) vs. Gaussian
s <- rt(100,df=4)
s <- rlnorm(100,meanlog=0,sdlog=1)
s <- rexp(100,1)
sn <- rnorm(100,mean=mean(s),sd=sqrt(var(s)))
qqplot(s,sn)

# Use fit instead to have "empirical" distribution for comparison
f_norm <- fitdist(s,'norm')
f_lnorm <- fitdist(s,'lnorm')
denscomp(list(f_norm,f_lnorm))
cdfcomp(list(f_norm,f_lnorm))
qqcomp(list(f_norm,f_lnorm))
ppcomp(list(f_norm,f_lnorm))

# Extreme value distributions: GEV at predefined values
s <- rnorm(100,0,1)
plot(s,ylim=c(-5,5))
points(rgev(100,mu=mean(s),sigma=sd(s),xi=1), col='blue')
points(rgev(100,mu=mean(s),sigma=sd(s),xi=-1), col='green')

# With fit
g <- gev.fit(s)
gev.diag(g)

#
# Demo 2: Extreme precipitation
#
# Read data
#setwd('C:/Users/salomon/switchdrive/HSLU/Nachhaltigkeit/Daten/Meteoschweiz/')
LU <- read.csv('Luzern-TS.csv', header=TRUE, sep=';')
Precipitation <- ts(LU$Precipitation, start=1864, frequency=12)


Precipitation_comp <- decompose(Precipitation)
plot(Precipitation_comp)
head(Precipitation_comp$trend)

Precipitation_trend <- na_kalman(Precipitation_comp$trend)
pacf(Precipitation_trend)
arima(na_kalman(Precipitation_trend), c(4,0,0))

adf.test(Precipitation_trend, k=4)

trend <- data.frame(YR=time(Precipitation_trend), PR=Precipitation_trend)
trend_t <- lm(trend$PR~trend$YR)
plot(trend)
abline(trend_t)

# Would need to remove trend in manual decomposition
# Excess distribution - check if same trend holds
pr <- data.frame(YR=time(Precipitation), PR=Precipitation)
pr_t <- lm(pr$PR~pr$YR)
pr_ex <- dplyr::filter(pr,PR>200)
pr_ex_t <- lm(pr_ex$PR~pr_ex$YR)
plot(pr)
abline(pr_t)
abline(pr_ex_t,col='green')

# Comparison of fit: All data vs. excess model 
pr_fit <- gev.fit(pr$PR)
gev.diag(pr_fit)
pr_fit$mle

pr_ex <- dplyr::filter(pr,PR>200)
pr_ex_fit <- gev.fit(pr_ex$PR)
gev.diag(pr_ex_fit)
pr_ex_fit$mle
