# R/gemini_helper.R — Reusable function to call Google Gemini API
#
# CHECKPOINT 3: This is an authenticated API — you need an API key.
#
# Get a free key at: https://aistudio.google.com
#   1. Sign in with Google
#   2. Get API key → Create API key
#   3. Copy the key
#   4. Paste it in your .env file (copy .env.example to .env first)
#
# This function takes a text summary of your data and returns
# a plain-language interpretation from Gemini.
#
# You will need: library(httr2)
#
# The Gemini API endpoint:
#   https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent
#
# The request body structure (JSON):
#   { contents: [{ parts: [{ text: "your prompt" }] }] }
#
# The API key goes in the URL as a query parameter: ?key=YOUR_KEY

library(httr2)

get_gemini_interpretation <- function(data_summary,
                                      system_prompt = NULL,
                                      retries = 3,
                                      backoff_seconds = c(1, 2, 4)) {

  api_key <- Sys.getenv("GEMINI_API_KEY")
  if (api_key == "" || api_key == "your-key-here") {
    return("Gemini API key not configured. Copy .env.example to .env and add your key.")
  }

  if (is.null(system_prompt)) {
    system_prompt <- paste(
      "You are a hydrologist writing a brief summary for a",
      "general audience. Explain the relationship between",
      "recent rainfall and stream gauge levels in 3-4",
      "sentences. Be specific about numbers and dates."
    )
  }

  prompt <- paste(system_prompt, "\n\nData:\n", data_summary)



  attempt <- 1
  while (attempt <= retries) {
    result <- tryCatch({
      resp <- request("https://generativelanguage.googleapis.com/v1beta") |>
        req_url_path_append("models/gemini-2.5-flash:generateContent") |>
        req_url_query(key = api_key) |>
        req_body_json(list(
          contents = list(list(
            parts = list(list(text = prompt))
          ))
        )) |>
        req_perform()

      body <- resp_body_json(resp)
      body$candidates[[1]]$content$parts[[1]]$text
    }, error = function(e) {
      e$message
    })

    if (!is.character(result) || length(result) == 0) {
      return("Could not generate interpretation: Empty response.")
    }

    if (!grepl("^HTTP 503", result)) {
      return(result)
    }

    if (attempt < retries) {
      Sys.sleep(backoff_seconds[min(attempt, length(backoff_seconds))])
    }
    attempt <- attempt + 1
  }

  paste("Could not generate interpretation:", "HTTP 503 Service Unavailable.")
}


  # --- Call the Gemini API ---
  # Use the same httr2 pattern: request() |> ... |> req_perform()
  # But this time you also need:
  #   req_url_path_append() to add the model endpoint
  #   req_url_query(key = api_key) to authenticate
  #   req_body_json() to send the prompt in the request body


  # --- Parse the response ---
  # body <- resp_body_json(resp)
  # The text is at: body$candidates[[1]]$content$parts[[1]]$text
