# Kenyan Media Facebook Sentiment & Content Analysis

An end-to-end **R** text mining and sentiment analysis pipeline designed to extract, clean, merge, and analyze Facebook posts and user comments across major Kenyan news outlets and public pages (including Citizen TV, K24, Daily Nation, The Standard, The Star, Tuko, and Statehouse Kenya).

---

## 🚀 Key Features

* **Automated Package Management:** Dynamic loader (`install_or_load_pack`) that checks and installs missing dependencies automatically.
* **Multi-Source Data Pipelines:** Standardizes raw Facebook posts and comments from diverse CSV datasets using `data.table` and `dplyr`.
* **Text Preprocessing & Cleaning:**
  * Deduplicates posts and comments based on unique message IDs.
  * Normalizes text case and replaces political slang/aliases (e.g., mapping `"hustler"` to `"tangatanga"`).
  * Strips emojis and non-ASCII/latin1 encoding artifacts.
  * Filters out standard English and custom localized Swahili/Kenyan stop words (e.g., *kwa*, *hii*, *wewe*, *kshs*, *nyandarua*).
* **NLP & Sentiment Analysis:**
  * Tokenization and frequency analysis using `tidytext`.
  * Polarity scoring of comments using `qdap::polarity`.
  * Sentiment classification into **Positive**, **Negative**, and **Neutral** metrics.
  * Comparative Word Cloud generation (`wordcloud::comparison.cloud`) for high-frequency positive vs. negative terms.
  * Targeted keyword extraction routines for positive and negative sentiment subsets.
* **Media Outlet Metrics & Visualizations:**
  * Distribution of post volume and user engagement across media outlets.
  * Engagement ratio calculated as **Comments per Post** by source using `ggplot2`.

---

## 🛠️ Prerequisites & Dependencies

The project relies on the following R packages:

```R
c(
  "rwhatsapp", "lubridate", "tidyverse", "tidytext", "stopwords", 
  "qdap", "magrittr", "dplyr", "readxl", "plotly", "ggplot2", 
  "ggthemes", "data.table", "readr", "tm", "wordcloud"
)
```

> **Note:** The script will automatically attempt to download and install missing packages during execution.

---

## 📂 Expected Directory Structure

```text
recording/
│
├── datasets/
│   ├── citizen.csv       # Facebook posts & comments for Citizen TV
│   ├── k24.csv           # Facebook posts & comments for K24
│   ├── nation.csv        # Facebook posts & comments for Nation
│   ├── standard.csv      # Facebook posts & comments for Standard Digital
│   ├── star.csv          # Facebook posts & comments for The Star
│   ├── statehouse.csv    # Facebook posts & comments for Statehouse Kenya
│   └── tuko.csv          # Facebook posts & comments for Tuko
│
└── main_analysis.R       # Primary analysis and visualization script
```

---

## 📊 Data Pipeline Workflow

1. **Ingestion & Filtering:** Imports raw `;`-delimited CSV files from `datasets/`. Separates posts (`query_type == "Facebook:/<page-id>/posts"`) from comments (`query_type == "Facebook:/<post-id>/comments"`).
2. **Relational Joining:** Merges comment records back to parent posts using post identifiers.
3. **Consolidation:** Binds dataset rows across all media sources into a unified data structure (`combined_sources`).
4. **Clean & Tokenize:** Drops non-ASCII characters, removes custom stop words, and tokenizes terms for frequency analysis.
5. **Polity & Sentiment Scoring:** Computes overall and grouped polarity scores to measure user sentiment distributions across platforms.

---

## 📈 Key Visualizations Generated

* **Most Frequent Conversation Words:** Lollipop bar chart of top terms used in public Facebook discussions.
* **User Sentiment Distribution:** Percentage breakdown of Positive, Negative, and Neutral comments.
* **Positive vs. Negative Comparison Cloud:** Visual word cloud differentiating prominent positive and negative lexicon.
* **Media Outlet Engagement Breakdown:**
  * Percentage of comments contributed by media house.
  * Percentage of posts contributed by media house.
  * Average **Comments per Post** comparative bar plot.

---

## ⚙️ How to Run

1. Open RStudio or an R terminal.
2. Update the working directory path at the top of the script if necessary:
   ```R
   setwd("path/to/your/project")
   ```
3. Execute the script to generate sentiment tables and interactive/static plots.