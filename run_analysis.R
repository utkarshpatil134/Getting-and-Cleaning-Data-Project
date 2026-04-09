
# Load files
features <- read.table("features.txt", stringsAsFactors = FALSE)
activity_labels <- read.table("activity_labels.txt", stringsAsFactors = FALSE)

# Training data
X_train <- read.table("train/X_train.txt")
y_train <- read.table("train/y_train.txt")
subject_train <- read.table("train/subject_train.txt")

# Test data
X_test <- read.table("test/X_test.txt")
y_test <- read.table("test/y_test.txt")
subject_test <- read.table("test/subject_test.txt")

# Column names
colnames(X_train) <- features[,2]
colnames(X_test) <- features[,2]

colnames(y_train) <- "Activity"
colnames(y_test) <- "Activity"

colnames(subject_train) <- "Subject"
colnames(subject_test) <- "Subject"

# Merge
train_data <- cbind(subject_train, y_train, X_train)
test_data <- cbind(subject_test, y_test, X_test)

merged_data <- rbind(train_data, test_data)

# Extract mean and std
mean_std <- grepl("mean\\(\\)|std\\(\\)", features[,2])
selected_columns <- c(TRUE, TRUE, mean_std)

data_mean_std <- merged_data[, selected_columns]

# Add activity names
data_mean_std$Activity <- factor(data_mean_std$Activity,
                                 levels = activity_labels[,1],
                                 labels = activity_labels[,2])

# Clean column names
names(data_mean_std) <- gsub("\\(\\)", "", names(data_mean_std))
names(data_mean_std) <- gsub("-", "_", names(data_mean_std))
names(data_mean_std) <- gsub("^t", "Time", names(data_mean_std))
names(data_mean_std) <- gsub("^f", "Frequency", names(data_mean_std))

# Create tidy dataset
library(dplyr)

tidy_data <- data_mean_std %>%
  group_by(Subject, Activity) %>%
  summarise_all(mean)

# Save file
write.table(tidy_data, "tidy_data.txt", row.names = FALSE)

