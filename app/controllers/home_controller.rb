class HomeController < ApplicationController
  def index
    @video_summary = VideoSummary.new
    @recent_summaries = VideoSummary.recent.limit(5)
  end
end
