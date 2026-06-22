class YoutubeUrlParserService
  class InvalidUrlError < StandardError; end

  YOUTUBE_PATTERNS = [
    %r{(?:https?://)?(?:www\.)?youtube\.com/watch\?.*v=([a-zA-Z0-9_-]{11})},
    %r{(?:https?://)?(?:www\.)?youtu\.be/([a-zA-Z0-9_-]{11})},
    %r{(?:https?://)?(?:www\.)?youtube\.com/embed/([a-zA-Z0-9_-]{11})},
    %r{(?:https?://)?(?:www\.)?youtube\.com/shorts/([a-zA-Z0-9_-]{11})},
    %r{(?:https?://)?(?:www\.)?youtube\.com/live/([a-zA-Z0-9_-]{11})}
  ].freeze

  def initialize(url)
    @url = url.to_s.strip
  end

  def call
    raise InvalidUrlError, "Please enter a YouTube URL." if @url.blank?

    video_id = extract_video_id
    raise InvalidUrlError, "That doesn't look like a valid YouTube URL." if video_id.blank?

    { video_id: video_id, normalized_url: "https://www.youtube.com/watch?v=#{video_id}" }
  end

  private

  def extract_video_id
    YOUTUBE_PATTERNS.each do |pattern|
      match = @url.match(pattern)
      return match[1] if match
    end

    bare_match = @url.match(/\A([a-zA-Z0-9_-]{11})\z/)
    bare_match&.[](1)
  end
end
