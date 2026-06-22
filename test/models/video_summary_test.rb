require "test_helper"

class VideoSummaryTest < ActiveSupport::TestCase
  test "valid video summary" do
    summary = VideoSummary.new(
      youtube_url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
      video_id: "dQw4w9WgXcQ",
      status: "pending"
    )

    assert summary.valid?
  end

  test "invalid without video_id" do
    summary = VideoSummary.new(youtube_url: "https://youtube.com", status: "pending")
    assert_not summary.valid?
  end

  test "invalid status" do
    summary = VideoSummary.new(
      youtube_url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
      video_id: "dQw4w9WgXcQ",
      status: "unknown"
    )
    assert_not summary.valid?
  end
end
