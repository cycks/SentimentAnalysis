setwd("K:/Work/June/week2/monday/recording")
libs <- c("rwhatsapp", "lubridate", "tidyverse",  "tidytext",  "stopwords", 
          "qdap",  "magrittr", "dplyr", "readxl", "plotly", "ggplot2",
          "ggthemes", "data.table", "readr", "tm", "wordcloud")

install_or_load_pack <- function(pack){
  create.pkg <- pack[!(pack %in% installed.packages()[, "Package"])]
  if (length(create.pkg))
    install.packages(create.pkg, 
                     dependencies = TRUE)
  lapply(libs, require, character.only = T, warn.conflicts=T, quietly=T)
}

install_or_load_pack(libs)
options(scipen = 50)
options(digits=2)




# ##############################################################################
# # Do the same thing you have done for K24 to citizen                         #
# ##############################################################################
citizen <- fread("datasets/citizen.csv", header=TRUE, sep=";") %>%
  dplyr::filter(message != "") %>% # Remove na in messages
  dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
  dplyr::mutate(message = tolower(message))

citizen_posts <- citizen %>%
  dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
  dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("page_id", "post_id"), "_") %>%
  dplyr::mutate(company = ifelse(page_id == "261061365404", "citizen")) %>%
  dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(post_message="message")


citizen_comments <- citizen %>%
  dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
  dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
  dplyr::select(-c(error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(comment_message="message")

citizen_coments_n_posts <- citizen_comments %>%
  dplyr::left_join(citizen_posts, by=c("comment_post_id"="post_id")) %>%
  dplyr::rename(post_id="comment_post_id") %>%
  tidyr::drop_na(page_id) %>%
  dplyr::mutate(., unique_id = row_number())


final_citizen <- citizen_coments_n_posts %>%
  na.omit(.)


################################################################################
k24 <- fread("datasets/k24.csv", header=TRUE, sep=";") %>%
  dplyr::filter(message != "")%>% # Remove na in messages
  dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
  dplyr::mutate(message = tolower(message))


k24_posts <- k24 %>%
  dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
  dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("page_id", "post_id"), "_") %>%
  dplyr::mutate(company = ifelse(page_id == "187678903140", "k24")) %>%
  dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(post_message="message")


k24_comments <- k24 %>%
  dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
  dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
  dplyr::select(-c(error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(comment_message="message")


################################################################################
# Combine posts and comments
k24_coments_n_posts <- k24_comments %>%
  dplyr::left_join(k24_posts, by=c("comment_post_id"="post_id")) %>%
  dplyr::rename(post_id="comment_post_id") %>%
  tidyr::drop_na(page_id) %>%
  dplyr::mutate(., unique_id = row_number())


final_k24 <- k24_coments_n_posts %>%
  na.omit(.)


 
# ##############################################################################
# Do the same thing you have done for K24 to Statehouse                        #
################################################################################
statehouse <- fread("datasets/statehouse.csv", header=TRUE, sep=";") %>%
  dplyr::filter(message != "")%>% # Remove na in messages
  dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
  dplyr::mutate(message = tolower(message))



################################################################################
statehouse_posts <- statehouse %>%
  dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
  dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("page_id", "post_id"), "_") %>%
  dplyr::mutate(company = ifelse(page_id == "623565507658977", "statehouse")) %>%
  dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(post_message="message")

###############################################################################
statehouse_comments <- statehouse %>%
  dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
  dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
  dplyr::select(-c(error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(comment_message="message")


# Combine posts and comments
statehouse_coments_n_posts <- statehouse_comments %>%
  dplyr::left_join(statehouse_posts, by=c("comment_post_id"="post_id")) %>%
  dplyr::rename(post_id="comment_post_id") %>%
  tidyr::drop_na(page_id) %>%
  dplyr::mutate(., unique_id = row_number())


final_statehouse <- statehouse_coments_n_posts %>%
  na.omit(.)

# ##############################################################################
# # Do the same thing you have done for K24 to ruto                            #
# ##############################################################################

# ruto <- fread("datasets/ruto.csv", header=TRUE, sep=";") %>%
#   dplyr::filter(message != "")%>% # Remove na in messages
#   dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
#   dplyr::mutate(message = tolower(message))
# 
# ruto_posts <- ruto %>%
#   dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
#   dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
#   tidyr::separate(object_id, c("page_id", "post_id"), "_")%>%
#   dplyr::mutate(company = ifelse(page_id == "244554088906469", "ruto")) %>%
#   dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
#                    level, query_status, query_time, query_type, path,
#                    created_time, object_type)) %>%
#   dplyr::rename(post_message="message")
# 
# ##############################################################################
# ruto_comments <- ruto %>%
#   dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
#   dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
#   tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
#   dplyr::select(-c(error.message, id, parent_id,
#                    level, query_status, query_time, query_type, path,
#                    created_time, object_type)) %>%
#   dplyr::rename(comment_message="message")
# 
# # ############################################################################
# # # Combine posts and comments
# ruto_coments_n_posts <- ruto_comments %>%
#   dplyr::left_join(ruto_posts, by=c("comment_post_id"="post_id")) %>%
#   dplyr::rename(post_id="comment_post_id") %>%
#   tidyr::drop_na(page_id) %>%
#   dplyr::mutate(., unique_id = row_number())
# 
# # Filter for comments or posts that contain the words bbi
# final_ruto <- ruto_coments_n_posts %>%
#   na.omit(.)


################################################################################
# Do the same thing you have done for K24 to raila                             #
################################################################################
# raila <- fread("datasets/raila.csv", header=TRUE, sep=";") %>%
#   dplyr::filter(message != "") %>% # Remove na in messages
#   dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
#   dplyr::mutate(message = tolower(message))
# 
# raila_posts <- raila %>%
#   dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
#   dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
#   tidyr::separate(object_id, c("page_id", "post_id"), "_") %>%
#   dplyr::mutate(company = ifelse(page_id == "301058486666221", "raila")) %>%
#   dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
#                    level, query_status, query_time, query_type, path,
#                    created_time, object_type)) %>%
#   dplyr::rename(post_message="message")
# 
# raila_comments <- raila %>%
#   dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
#   dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
#   tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
#   dplyr::select(-c(error.message, id, parent_id,
#                    level, query_status, query_time, query_type, path,
#                    created_time, object_type)) %>%
#   dplyr::rename(comment_message="message")
# 
# # Combine posts and comments
# raila_coments_n_posts <- raila_comments %>%
#   dplyr::left_join(raila_posts, by=c("comment_post_id"="post_id")) %>%
#   dplyr::rename(post_id="comment_post_id") %>%
#   tidyr::drop_na(page_id)
# 
# 
# # Filter for comments or posts that contain the words bbi
# final_raila <- raila_coments_n_posts %>%
#   na.omit(.)


################################################################################
# Do the same thing you have done for K24 to nation                            #
################################################################################
nation <- fread("datasets/nation.csv", header=TRUE, sep=";") %>%
  dplyr::filter(message != "") %>% # Remove na in messages
  dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
  dplyr::mutate(message = tolower(message))

nation_posts <- nation %>%
  dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
  dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("page_id", "post_id"), "_") %>%
  dplyr::mutate(company = ifelse(page_id == "105983259496", "nation")) %>%
  dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(post_message="message")

nation_comments <- nation %>%
  dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
  dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
  dplyr::select(-c(error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(comment_message="message")

# Combine posts and comments
nation_coments_n_posts <- nation_comments %>%
  dplyr::left_join(nation_posts, by=c("comment_post_id"="post_id")) %>%
  dplyr::rename(post_id="comment_post_id") %>%
  tidyr::drop_na(page_id) %>%
  dplyr::mutate(., unique_id = row_number())

# Filter for comments or posts that contain the words bbi
final_nation <- nation_coments_n_posts %>%
  na.omit(.)

################################################################################
# Do the same thing you have done for K24 to tuko                              #
################################################################################
tuko <- fread("datasets/tuko.csv", header=TRUE, sep=";") %>%
  dplyr::filter(message != "") %>% # Remove na in messages
  dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
  dplyr::mutate(message = tolower(message))

tuko_posts <- tuko %>%
  dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
  dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("page_id", "post_id"), "_") %>%
  dplyr::mutate(company = ifelse(page_id == "438216603021915", "tuko")) %>%
  dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(post_message="message")

tuko_comments <- tuko %>%
  dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
  dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
  dplyr::select(-c(error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(comment_message="message")

# Combine posts and comments
tuko_coments_n_posts <- tuko_comments %>%
  dplyr::left_join(tuko_posts, by=c("comment_post_id"="post_id")) %>%
  dplyr::rename(post_id="comment_post_id") %>%
  tidyr::drop_na(page_id) %>%
  dplyr::mutate(., unique_id = row_number())

# Filter for comments or posts that contain the words bbi
final_tuko <- tuko_coments_n_posts %>%
  na.omit(.)

################################################################################
# Do the same thing you have done for K24 to standard                          #
################################################################################
standard <- fread("datasets/standard.csv", header=TRUE, sep=";") %>%
  dplyr::filter(message != "") %>% # Remove na in messages
  dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
  dplyr::mutate(message = tolower(message))

standard_posts <- standard %>%
  dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
  dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("page_id", "post_id"), "_") %>%
  dplyr::mutate(company = ifelse(page_id == "88201339429", "standard")) %>%
  dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(post_message="message")

standard_comments <- standard %>%
  dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
  dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
  dplyr::select(-c(error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(comment_message="message")

# Combine posts and comments
standard_coments_n_posts <- standard_comments %>%
  dplyr::left_join(standard_posts, by=c("comment_post_id"="post_id")) %>%
  dplyr::rename(post_id="comment_post_id") %>%
  tidyr::drop_na(page_id) %>%
  dplyr::mutate(., unique_id = row_number())

# Filter for comments or posts that contain the words bbi
final_standard <- standard_coments_n_posts %>%
  na.omit(.)


################################################################################
# Do the same thing you have done for K24 to star                              #
################################################################################
star <- fread("datasets/star.csv", header=TRUE, sep=";") %>%
  dplyr::filter(message != "") %>% # Remove na in messages
  dplyr::distinct(id, message, .keep_all = TRUE) %>% # Remove duplicates using message and id
  dplyr::mutate(message = tolower(message))

star_posts <- star %>%
  dplyr::filter(query_type=="Facebook:/<page-id>/posts") %>% # filter posts only
  dplyr::mutate(posts_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("page_id", "post_id"), "_") %>%
  dplyr::mutate(company = ifelse(page_id == "224865787558662", "star")) %>%
  dplyr::select(-c(like_count, comment_count, error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(post_message="message")

star_comments <- star %>%
  dplyr::filter(query_type=="Facebook:/<post-id>/comments") %>% # comments only
  dplyr::mutate(comment_created_time=as.POSIXct(created_time)) %>%
  tidyr::separate(object_id, c("comment_post_id", "comment_id"), "_") %>%
  dplyr::select(-c(error.message, id, parent_id,
                   level, query_status, query_time, query_type, path,
                   created_time, object_type)) %>%
  dplyr::rename(comment_message="message")

# Combine posts and comments
star_coments_n_posts <- star_comments %>%
  dplyr::left_join(star_posts, by=c("comment_post_id"="post_id")) %>%
  dplyr::rename(post_id="comment_post_id") %>%
  tidyr::drop_na(page_id)


# Filter for comments or posts that contain the words bbi
final_star <- star_coments_n_posts %>%
  na.omit(.)

################################################################################
# Start analysis after combining bbi comments from all sources                 #
################################################################################
combined_sources <- dplyr::bind_rows(final_citizen, final_k24, final_nation, 
                                     final_statehouse, final_standard, 
                                     final_star, final_tuko) %>%
  dplyr::select(-c( "object_key.x",  "object_key.y")) %>%
  dplyr::mutate(., unique_id = row_number()) %>%
  dplyr::mutate(comment_message = gsub("hustler", "tangatanga",
                                       comment_message)) %>%
  dplyr::mutate(post_message = gsub("hustler", "tangatanga",
                                    post_message))


################################################################################
# Remove emojis from the post_message and comment_message_columns              #
################################################################################
combined_sources$comment_message <- sapply(combined_sources$comment_message,
                                           function(row) iconv(row,
                                                               "latin1",
                                                               "ASCII",
                                                               sub=""))
combined_sources$post_message <- sapply(combined_sources$post_message,
                                        function(row) iconv(row,
                                                            "latin1",
                                                            "ASCII",
                                                            sub=""))

to_remove <- c(stopwords("en"),
               "the","can","know","omitted","of","https","and",
               "to","a","na","nyandarua","media","county",
               "counties","people","business", "guide", "ni","kwa",
               "ya","kshs","si","hii","wa","sana","acre",
               "wewe","acres","ama","tu","yeah","hapa",
               "kama","ndio","ata","ksh","call", "good", "us",
               "one","like","just","also"
)


################################################################################
# Find the most said words                                                     #
################################################################################
# Create a list of custom stopwords that should be added
word <- c("rip", "soul", "rest", "president", "kenya", "god")
lexicon <-  rep("custom", times=length(word))

# Create a dataframe from the two vectors above
mystopwords <- data.frame(word, lexicon)
names(mystopwords) <- c("word", "lexicon")

# Add the dataframe to stop_words df that exists in the library stopwords
stop_words <-  dplyr::bind_rows(stop_words, mystopwords)


combined_sources %>%
  tidytext::unnest_tokens(input = comment_message, output = word) %>%
  dplyr:: filter(!word %in% to_remove) %>%
  dplyr::anti_join(stop_words) %>%
  count(word) %>%
  # PLOT TOP 30 MOST USED WORDS IN CONVERSATION
  top_n(15, n) %>%
  arrange(desc(n)) %>%
  ggplot(aes(x=reorder(word,n), y=n, fill=n, color=n)) +
  geom_col(show.legend = FALSE, width = .1) +
  geom_point(show.legend = FALSE, size = 3) +
  scale_fill_gradient(low="#2b83ba",high="#d7191c") +
  scale_color_gradient(low="#2b83ba",high="#d7191c") +
  ggtitle("Words most used in conversation in general") +
  xlab("Words") +
  ylab("Number of times the word was used") +
  coord_flip() +
  theme_minimal() +
  theme(axis.text=element_text(size=12),
        axis.title=element_text(size=14))


sent_polarity <- combined_sources %$% polarity(comment_message)
sent_polarity

# ggplot(sent_polarity$all, aes(x = polarity, y = ..density..)) +
#   geom_histogram(binwidth = 0.25, fill = "#bada55", colour = "grey60") +
#   geom_density(size = 0.75) +
#   theme_gdocs()

facebook_chat <- combined_sources %$% polarity(comment_message, unique_id)

facebook_chat

facebook_chat_df <- as.data.frame(facebook_chat$all)



sent_each <- scores(facebook_chat) %>%
  mutate(surpport_status = case_when(ave.polarity > 0 ~ "Positive",
                                     ave.polarity < 0 ~ "Negative",
                                     ave.polarity == 0 ~ "Neutral"))

percentage_sent_each <- as.data.frame(table(sent_each$surpport_status)) %>%
  dplyr::rename(k24surpport = Var1, count = Freq) %>%
  dplyr::mutate(percentage = 100*(count/sum(count))) %>%
  dplyr::mutate(percentage = format(round(percentage, 2), nsmall = 2))

# Graph showing the percentage of positive and negative sentiments
percentage_sent_each %>%
  ggplot(aes(x = reorder(k24surpport, count), 
             y = percentage, fill = percentage)) +
  geom_bar(stat = "identity") +
  ylab("Percentage") + xlab("User Sentiments") +
  ggtitle("Sentiments From Facebook") +
  geom_text(aes(label=percentage), vjust=-0.3, size=12)+
  theme_minimal() +
  theme(text=element_text(size=21, face="bold"))



# ##############################################################################
# 16. Word cloud - Negative and positive word                                  #
# ##############################################################################
remove.chat <- paste(c("good", "and","facebook", "like", "peace",
                       "happy", "welcome", "get", "recovery", "rest",
                       "rip", "rest", "god"), collapse = '|')

chat_df <- sent_polarity$all %>%
  # Select text.var as text and polarity
  dplyr::select(text = text.var, polarity = polarity) %>%
  dplyr::filter(!str_detect(text, remove.chat))

pol_subsections <- function(df) {
  x.pos <- subset(df$text, df$polarity > 0)
  x.neg <- subset(df$text, df$polarity < 0)
  x.pos <- paste(x.pos, collapse = " ")
  x.neg <- paste(x.neg, collapse = " ")
  all.terms <- c(x.pos, x.neg)
  return(all.terms)
}


# Apply custom function pol_subsections()
all_terms <- pol_subsections(chat_df)

all_corpus <- all_terms %>%
  # Source from a vector
  VectorSource() %>%
  # Make a volatile corpus
  VCorpus()

all_tdm <- TermDocumentMatrix(
  # Create TDM from corpus
  all_corpus,
  control = list(
    # Use English stopwords
    stopwords = stopwords(kind = "en"),
    # Yes, remove the punctuation
    removePunctuation = TRUE
  )
) %>%
  # Convert to matrix
  as.matrix() %>%
  # Set column names
  set_colnames(c("positive", "negative"))


#Word cloud of top positive and negative words

comparison.cloud(
  # Create plot from the all_tdm matrix
  all_tdm,
  # Limit to 50 words
  max.words = 50,
  # Use darkgreen and darkred colors
  colors = c("darkgreen", "darkred")
)



################################################################################
# Function used to filter comments by keyword

# filter_df_by_keyword <- function(df,  keyword) {
#   returned_df <- df %>%
#     filter(str_detect(comment_message, keyword)) %>%
#     dplyr::select(comment_message, company) %>%
#     sample_n(., 20)
#   return(returned_df)
# }
# 
# returned_df <- filter_df_by_keyword (combined_sources, "raila")
# View(returned_df)


################################################################################
# Filter for words from the positive side of word cloud

filter_positive_df_by_keyword <- function(df, found_polarity, keyword) {
  facebook_chat_df <- dplyr::left_join(df, found_polarity) %>%
    dplyr::filter(polarity > 0)%>%
    dplyr::select(c(comment_message, polarity, company, post_message))
  returned_df <- facebook_chat_df %>%
    filter(str_detect(comment_message, keyword)) %>%
    sample_n(., length(.$comment_message))
  return(returned_df)
}

positive_comments <- filter_positive_df_by_keyword(combined_sources,
                                                   facebook_chat_df,
                                                   "baba")
View(positive_comments)

################################################################################
# Filter for words from the negative side of word cloud

filter_negative_df_by_keyword <- function(df, found_polarity, keyword) {
  facebook_chat_df <- dplyr::left_join(df, found_polarity) %>%
    dplyr::filter(polarity < 0) %>%
    dplyr::select(c(comment_message, polarity, company, post_message))
  returned_df <- facebook_chat_df %>%
    filter(str_detect(comment_message, keyword)) %>%
    sample_n(., length(.$comment_message))
  return(returned_df)
}


negative_comments <- filter_negative_df_by_keyword(combined_sources,
                                                   facebook_chat_df,
                                                   "government")
View(negative_comments)


################################################################################
statehouse <- statehouse %>%
  dplyr::mutate(parent_id=as.character(parent_id))

ruto <- ruto %>%
  dplyr::mutate(parent_id=as.character(parent_id))

standard <- standard %>%
  dplyr::mutate(parent_id=as.character(parent_id))

tuko <- tuko %>%
  dplyr::mutate(parent_id=as.character(parent_id))

k24 <- k24 %>%
  dplyr::mutate(parent_id=as.character(parent_id))

raila <- raila %>%
  dplyr::mutate(parent_id=as.character(parent_id))

nation <- nation %>%
  dplyr::mutate(parent_id=as.character(parent_id))

star <- star %>%
  dplyr::mutate(parent_id=as.character(parent_id))

citizen <- citizen %>%
  dplyr::mutate(parent_id=as.character(parent_id))


combined_raw_data <- dplyr::bind_rows(citizen, k24, nation, 
                                      standard, statehouse, star, tuko)

combined_raw_posts <- combined_raw_data %>%
  dplyr::filter(query_type=="Facebook:/<page-id>/posts")

combined_raw_comments <- combined_raw_data %>%
  dplyr::filter(query_type=="Facebook:/<post-id>/comments")

total_posts <- length(combined_raw_posts$level)
total_posts

total_comments <- length(combined_raw_comments$level)
total_comments

total_posts_and_comments <- total_posts + total_comments

################################################################################
# Create summaries from posts and comments
################################################################################
summarised_comments <- combined_sources %>%
  dplyr::group_by(company) %>%
  dplyr::summarise(comment_count = n()) %>%
  dplyr::mutate(percentage = 100*(comment_count/sum(comment_count))) %>%
  dplyr::mutate(percentage = format(round(percentage, 2), nsmall = 2))


summarised_comments %>%
  ggplot(aes(x = reorder(company, comment_count), 
             y = percentage, fill = company)) +
  geom_bar(stat = "identity") +
  ylab("Percentage") + xlab("User Sentiments") +
  ggtitle("Percentage of Comments by Media House") +
  geom_text(aes(label=percentage), vjust=-0.3, size=5)+
  theme_minimal() +
  theme(text=element_text(size=12, face="bold"))


summarised_posts <- combined_sources %>%
  dplyr::distinct(., post_id, .keep_all=TRUE) %>%
  dplyr::group_by(company) %>%
  dplyr::summarise(post_count = n()) %>%
  dplyr::mutate(percentage = 100*(post_count/sum(post_count))) %>%
  dplyr::mutate(percentage = format(round(percentage, 2), nsmall = 2))


summarised_posts %>%
  ggplot(aes(x = reorder(company, post_count), 
             y = percentage, fill = company)) +
  geom_bar(stat = "identity") +
  ylab("Percentage") + xlab("User Sentiments") +
  ggtitle("Percentage of Posts by Media House") +
  geom_text(aes(label=percentage), vjust=-0.3, size=5)+
  theme_minimal() +
  theme(text=element_text(size=12, face="bold"))

comments_per_post <- summarised_comments %>%
  dplyr::left_join(summarised_posts, by="company") %>%
  select(-contains("percentage")) %>%
  dplyr::mutate(comments_per_post = comment_count/post_count) %>%
  dplyr::mutate(percentage = 100*(comments_per_post/sum(comments_per_post))) %>%
  dplyr::mutate(comments_per_post = format(round(comments_per_post, 2),
                                           nsmall = 2)) 

comments_per_post %>%
  ggplot(aes(x = reorder(company, percentage),
             y = comments_per_post, fill = company)) +
  geom_bar(stat = "identity") +
  ylab("Comments per Post") + xlab("Comments per Post") +
  ggtitle("Comments per Post by Source") +
  geom_text(aes(label=comments_per_post), vjust=-0.3, size=5) +
  theme_minimal() +
  theme(text=element_text(size=12, face="bold"))




