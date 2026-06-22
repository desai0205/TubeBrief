require "youtube_rb/transcript"

class YoutubeTranscriptService
  class TranscriptUnavailableError < StandardError; end
  class NetworkError < StandardError; end

  def initialize(video_id)
    @video_id = video_id
  end

  def call
    segments = YoutubeRb::Transcript::YouTubeTranscriptApi.new.fetch(@video_id, languages: %w[en en-US en-GB])
    transcript = segments.map { |segment| segment.text }.join(" ").squeeze(" ").strip

    raise TranscriptUnavailableError, "The transcript for this video is empty." if transcript.blank?

    { transcript: transcript, title: fetch_video_title }
  rescue YoutubeRb::Transcript::TranscriptsDisabled
    raise TranscriptUnavailableError, "Subtitles are disabled for this video. Try a different video with captions turned on."
  rescue YoutubeRb::Transcript::NoTranscriptFound, YoutubeRb::Transcript::NoTranscriptAvailable
    raise TranscriptUnavailableError, "No captions are available for this video in a supported language."
  rescue YoutubeRb::Transcript::VideoUnavailable
    raise TranscriptUnavailableError, "This video is unavailable or private."
  rescue YoutubeRb::Transcript::RequestBlocked, YoutubeRb::Transcript::IpBlocked
    raise NetworkError, "YouTube blocked the transcript request. Please try again later."
  rescue YoutubeRb::Transcript::YouTubeRequestFailed => e
    raise NetworkError, "Could not reach YouTube. Please check your connection and try again."
  rescue SocketError, Errno::ECONNREFUSED, Net::OpenTimeout, Net::ReadTimeout => e
    raise NetworkError, "Could not reach YouTube. Please check your connection and try again. (#{e.class})"
  rescue TranscriptUnavailableError, NetworkError
    raise
  rescue StandardError => e
    Rails.logger.error("[YoutubeTranscriptService] #{e.class}: #{e.message}")
    raise TranscriptUnavailableError, "Unable to fetch the transcript for this video."
  end

  private

  def fetch_video_title
    uri = URI("https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=#{@video_id}&format=json")
    response = Net::HTTP.get_response(uri)
    return "YouTube Video" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)["title"]
  rescue StandardError
    "YouTube Video"
  end
end
