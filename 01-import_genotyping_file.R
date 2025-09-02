# Load package
library(tidyverse)
library(readxl)

# Define file, sheet, and starting row
file_path <- "X:/Holmen Lab/Genotyping/Genotyping Results HCI.xlsx"
sheet_name <- "HCI"   # or use sheet = 2 for the 2nd sheet

#set row to start data import
start_row <- 27000



# Step 1: get header row (row 1, even if shorter)
header <- read_excel(file_path, sheet = sheet_name, n_max = 1, col_names = FALSE)
header <- as.character(header[1, ])

# Step 2: read data from row 27000
df <- read_excel(file_path, sheet = sheet_name, skip = start_row - 1, col_names = TRUE)

# Step 3: replace the first n column names with your header
names(df)[seq_along(header)] <- header


#clean up names for easier use
df1<-df%>%janitor::clean_names()%>%
  rename(mouse_id=hci)

#pull only the rows that are actual mice (not cage headers)
df2 <- df1 %>%
  filter(str_detect(mouse_id, "^[0-9]{5}")) %>%
  select(mouse_id, death_date) %>%
  
  # clean up death_date column
  mutate(
    death_date_note = if_else(
      !str_detect(death_date, "^[0-9]{5}"),
      death_date,
      NA_character_    # force NA to be character
    ),
    death_date = if_else(
      str_detect(death_date, "^[0-9]{5}"),
      as_date(as.numeric(death_date), origin = "1899-12-30"),  # convert only when numeric
      as_date(NA_real_)  # force NA to be Date type
    )
  )




