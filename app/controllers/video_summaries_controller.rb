class VideoSummariesController < ApplicationController
  before_action :set_video_summary, only: :show

  def index
    @video_summaries = VideoSummary.recent
  end

  def show
  end

  def create
    parsed = YoutubeUrlParserService.new(video_summary_params[:youtube_url]).call

    @video_summary = VideoSummary.new(
      youtube_url: parsed[:normalized_url],
      video_id: parsed[:video_id],
      status: "pending"
    )

    if @video_summary.save
      GenerateVideoSummaryJob.perform_later(@video_summary.id)
      redirect_to @video_summary, notice: "Summary generation started. This may take a minute."
    else
      redirect_to root_path, alert: @video_summary.errors.full_messages.to_sentence
    end
  rescue YoutubeUrlParserService::InvalidUrlError => e
    redirect_to root_path, alert: e.message
  end

  private

  def set_video_summary
    @video_summary = VideoSummary.find(params[:id])
  end

  def video_summary_params
    params.require(:video_summary).permit(:youtube_url)
  end
end
