class OpenaiSummaryService
  class ApiError < StandardError; end
  class NetworkError < StandardError; end

  SYSTEM_PROMPT = <<~PROMPT.freeze
    You are an expert video content analyst. Given a YouTube video transcript, produce a structured summary.

    Respond with valid JSON only (no markdown fences) using this exact schema:
    {
      "short_summary": "A concise summary between 150 and 200 words.",
      "key_takeaways": ["bullet point 1", "bullet point 2"],
      "important_topics": ["topic 1", "topic 2"],
      "action_items": ["action 1", "action 2"]
    }

    Rules:
    - short_summary must be 150-200 words.
    - key_takeaways: 4-8 concise bullet points.
    - important_topics: main themes discussed.
    - action_items: practical next steps if applicable; use an empty array if none apply.
  PROMPT

  def initialize(transcript, title: nil)
    @transcript = transcript
    @title = title
  end

  def call
    client = build_client
    truncated = @transcript.truncate(100_000, omission: "…")

    response = client.chat(
      parameters: {
        model: model_name,
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user", content: user_prompt(truncated) }
        ],
        temperature: 0.4,
        response_format: { type: "json_object" }
      }
    )

    content = response.dig("choices", 0, "message", "content")
    raise ApiError, "The AI returned an empty response." if content.blank?

    parse_response(content)
  rescue Faraday::ConnectionFailed, Faraday::TimeoutError, SocketError, Errno::ECONNREFUSED => e
    raise NetworkError, "Could not reach the AI service. Please check your connection. (#{e.class})"
  rescue OpenAI::Error => e
    raise ApiError, "AI summarization failed: #{e.message}"
  end

  private

  def build_client
    OpenAI::Client.new(
      access_token: api_key,
      uri_base: api_base_url,
      request_timeout: 120
    )
  end

  def api_key
    ENV.fetch("GROQ_API_KEY")
  rescue KeyError
    raise ApiError, "GROQ_API_KEY is not configured. Add it to your .env file."
  end

  def api_base_url
    base = ENV.fetch("GROQ_BASE_URL", "https://api.groq.com/openai")
    base.end_with?("/v1") ? base : "#{base}/v1"
  end

  def model_name
    ENV.fetch("GROQ_MODEL", "llama-3.3-70b-versatile")
  end

  def user_prompt(transcript)
    parts = []
    parts << "Video title: #{@title}" if @title.present?
    parts << "Transcript:\n#{transcript}"
    parts.join("\n\n")
  end

  def parse_response(content)
    data = JSON.parse(content)

    {
      short_summary: data["short_summary"].to_s.strip,
      key_takeaways: Array(data["key_takeaways"]).map(&:to_s).reject(&:blank?),
      important_topics: Array(data["important_topics"]).map(&:to_s).reject(&:blank?),
      action_items: Array(data["action_items"]).map(&:to_s).reject(&:blank?)
    }
  rescue JSON::ParserError
    raise ApiError, "The AI returned an invalid response format."
  end
end
