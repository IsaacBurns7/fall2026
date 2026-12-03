# ---- Import ----
pc <- read.table("PorousCarbon.txt", header = TRUE)
pc$temp <- as.factor(pc$temp)   # must be a factor, not numeric
str(pc)

# ---- Summary statistics ----
k <- nlevels(pc$temp)                       # 4
n <- as.numeric(table(pc$temp))[1]          # 5 per group
ns <- table(pc$temp)                        # group sizes n_i (5 each here)
N <- nrow(pc)                               # 20
means <- tapply(pc$values, pc$temp, mean)
vars  <- tapply(pc$values, pc$temp, var)
#means; vars
print("---Means---")
print(means)
print("---Vars---")
print(vars)

# ---- Fit one-way ANOVA ----
fit <- aov(values ~ temp, data = pc)
print("--- One way anova fit ---")
print(summary(fit))

# ---- (a) Tukey's 95% simultaneous CIs: intermediate quantities ----
MSE <- sum(residuals(fit)^2) / (N - k)      # = mean(vars) for equal n
q   <- qtukey(0.95, nmeans = k, df = N - k) # Q_{0.05, 4, 16}
c(MSE = MSE, q = q)

# Tukey-Kramer half-width for each pair (i, j):
#   q * sqrt( MSE/2 * (1/n_i + 1/n_j) )
# Reduces to q * sqrt(MSE/n) when all n_i are equal.
HSD <- q * sqrt(MSE / 2 * outer(1 / ns, 1 / ns, "+"))
print(HSD)

# All pairwise differences compared to HSD (hand-calculation check)
d <- outer(means, means, "-")
print(d)
print(abs(d) > HSD) # TRUE = significantly different

# ---- (a) Tukey's method via TukeyHSD ----
tk <- TukeyHSD(fit, conf.level = 0.95)
print(tk)

# Pairs whose CI excludes 0 (adjusted p < 0.05)
tk$temp[tk$temp[, "p adj"] < 0.05, ]

# ---- (a) Plot of the simultaneous CIs ----
par(mar = c(5, 8, 4, 2))                    # widen left margin for labels
plot(tk, las = 1)
par(mar = c(5, 4, 4, 2))

# ---- (c) Means in increasing order (for the underline display) ----
print(sort(means))