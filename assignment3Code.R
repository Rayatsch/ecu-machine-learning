# Assignment 3: Data Cleaning and ML Preparation Script
# Student name: Abdul Syarif bin Abdul Halim
# Student number: 10677158

# =============================
# Load Libraries
# =============================

library(tidyverse)
library(caret)
library(e1071)
library(forcats)
library(rpart)      # CART
library(rpart.plot) # Plotting Cart
library(ranger)     # Random Forest
library(pROC)       # AUC Calculation
library(glmnet)     #Penalised regression
library(ggplot2)

# =============================
# Load and Prepare Data
# =============================

# Load dataset
dat <- read.csv("WACY-COM.csv", na.strings=NA, stringsAsFactors=TRUE)

# Set seed for reproducibility (Replace with your Student ID)
set.seed(10677158)  # Change this to your actual student ID

# Select a random sample of 400 rows
selected.rows <- sample(1:nrow(dat), size=400, replace=FALSE)

# Create the sub-sample dataset
mydata <- dat[selected.rows, ]

# Replace -1 with NA across all columns
mydata[mydata == -1] <- NA


# ---------------------------------------------------------------------------
# 1. General data preparation and cleaning
# ---------------------------------------------------------------------------

# Clean data based on Assignment 1 feedback
# Replace negative values with NA
# Impute missing numeric values with mean

numeric_columns <- c("Hits", "Average.Request.Size.Bytes", "Attack.Window.Seconds",
                     "Average.Attacker.Payload.Entropy.Bits", "Attack.Source.IP.Address.Count",
                     "Average.ping.to.attacking.IP.milliseconds", "Average.ping.variability",
                     "Individual.URLs.requested", "IP.Range.Trust.Score")

# Impute missing numeric values with mean
for(col in numeric_columns) {
  if(col %in% names(mydata)) {
    mydata[[col]][is.na(mydata[[col]])] <- mean(mydata[[col]], na.rm = TRUE)
  }
}

#Merge OS categories Windows Server 2008 and Windows 10 into one
mydata$Source.OS.Detected <- fct_collapse(as.factor(mydata$Source.OS.Detected),
                                          Windows_All = c ("Windows 10", "Windows Server 2008"))

#Merge Honeypot categories
# Check and merge only existing levels to avoid warning
available_levels <- levels(as.factor(mydata$Target.Honeypot.Server.OS))

mydata$Target.Honeypot.Server.OS <- fct_collapse(as.factor(mydata$Target.Honeypot.Server.OS),
                                                 Windows_DeskServ = intersect(c("Windows (Desktops)", "Windows (Servers)"), available_levels),
                                                 MacOS_Linux = intersect(c("Linux", "MacOS (ALL)"), available_levels)
)


#Apply Transformation
mydata$Average.ping.variability <- log(mydata$Average.ping.variability)
mydata$Hits <- sqrt(mydata$Hits)
mydata$Attack.Source.IP.Address.Count <- sqrt(mydata$Attack.Source.IP.Address.Count)
mydata$Average.ping.to.attacking.IP.milliseconds <- sqrt(mydata$Average.ping.to.attacking.IP.milliseconds)
mydata$Individual.URLs.requested <- sqrt(mydata$Individual.URLs.requested)

# Drop rows with missing or invalid APT values
mydata <- mydata %>% filter(APT %in% c("Yes", "No"))

# Convert APT into factor
mydata$APT <- as.factor(mydata$APT)

#Clean data
WACY_COM_cleaned <- na.omit(mydata)

# Partition into training and testing sets (30% training 70% tests)
set.seed(10677158)
train_index <- createDataPartition(WACY_COM_cleaned$APT, p = 0.3, list = FALSE)
train_data <- WACY_COM_cleaned[train_index, ]
test_data <- WACY_COM_cleaned[-train_index, ]

#Export data sets
write.csv(train_data, "train_data.csv", row.names = FALSE)
write.csv(test_data, "test_data.csv", row.names = FALSE)

# ---------------------------------------------------------------------------
# 2. Compare the Performance of Different ML Algorithms
# ---------------------------------------------------------------------------


set.seed(10677158)
models.list1 <- c("Logistic Ridge Regression", "Logistic LASSO Regression", "Logistic Elastic-Net Regression")
models.list2 <- c("Classification Tree", "Bagging Tree", "Random Forest")
myModels <- c(sample(models.list1, size = 1), sample(models.list2, size = 2))
myModels %>% data.frame
print(myModels)

#Return results [Logistic Ridge, Random Forest and Classification Tree]


cat("\n", "===================================", "\n")
cat("          Logistic Ridge          ", "\n")
cat(      "===================================", "\n")

# Logistic ridge regression using glmnet
set.seed(10677158)
x <- model.matrix(APT ~ ., data = train_data)[, -1]
y <- train_data$APT
cv_ridge <- cv.glmnet(x, y, family = "binomial", alpha = 0, type.measure = "class")
print(cv_ridge)
cat("Best lambda (Ridge):", cv_ridge$lambda.min, "\n")


# Random Forest

cat("\n", "===================================", "\n")
cat("          Random Forest          ", "\n")
cat(      "===================================", "\n")
set.seed(10677158)
tunegrid_rf <- expand.grid(
  mtry = c(2, 4, 6),
  splitrule = "gini",
  min.node.size = c(1, 5, 10)
)
rf_model <- train(APT ~ ., data = train_data, method = "ranger",
                  trControl = trainControl(method = "cv", number = 5),
                  tuneGrid = tunegrid_rf, metric = "Accuracy")
print(rf_model)
pred_rf <- predict(rf_model, newdata = test_data)

confusionMatrix(pred_rf, test_data$APT, positive = "Yes")



# Classification Tree

cat("\n", "===================================", "\n")
cat("          Classicification Tree          ", "\n")
cat(      "===================================", "\n")
set.seed(10677158)
tunegrid_tree <- expand.grid(cp = seq(0.001, 0.01, length.out = 3))
tree_model <- train(APT ~ ., data = train_data, method = "rpart",
                    trControl = trainControl(method = "cv", number = 5),
                    tuneGrid = tunegrid_tree, metric = "Accuracy")

print(tree_model)


pred_tree <- predict(tree_model, newdata = test_data)
confusionMatrix(pred_tree, test_data$APT, positive = "Yes")

