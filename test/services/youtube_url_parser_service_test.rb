require "test_helper"

class YoutubeUrlParserServiceTest < ActiveSupport::TestCase
  test "parses standard watch url" do
    result = YoutubeUrlParserService.new("https://www.youtube.com/watch?v=dQw4w9WgXcQ").call
    assert_equal "dQw4w9WgXcQ", result[:video_id]
  end

  test "parses youtu.be url" do
    result = YoutubeUrlParserService.new("https://youtu.be/dQw4w9WgXcQ").call
    assert_equal "dQw4w9WgXcQ", result[:video_id]
  end

  test "raises on invalid url" do
    assert_raises(YoutubeUrlParserService::InvalidUrlError) do
      YoutubeUrlParserService.new("https://example.com").call
    end
  end
end
