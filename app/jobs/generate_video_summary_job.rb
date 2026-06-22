class GenerateVideoSummaryJob < ApplicationJob
  queue_as :default

  retry_on OpenaiSummaryService::NetworkError, wait: 10.seconds, attempts: 2

  def perform(video_summary_id)
    video_summary = VideoSummary.find(video_summary_id)
    process_summary(video_summary)
  rescue ActiveRecord::RecordNotFound => e
    Rails.logger.error("[GenerateVideoSummaryJob] #{e.message}")
  end

  private

  def process_summary(video_summary)
    video_summary.update!(status: "processing")
    broadcast_update(video_summary)

    result = YoutubeTranscriptService.new(video_summary.video_id).call
    video_summary.update!(title: result[:title], transcript: result[:transcript])

    summary = OpenaiSummaryService.new(result[:transcript], title: result[:title]).call

    video_summary.update!(
      short_summary: summary[:short_summary],
      key_takeaways: summary[:key_takeaways].to_json,
      important_topics: summary[:important_topics].to_json,
      action_items: summary[:action_items].to_json,
      status: "completed",
      error_message: nil
    )
    broadcast_update(video_summary)
  rescue YoutubeUrlParserService::InvalidUrlError => e
    mark_failed(video_summary, e.message)
  rescue YoutubeTranscriptService::TranscriptUnavailableError => e
    mark_failed(video_summary, e.message)
  rescue YoutubeTranscriptService::NetworkError => e
    mark_failed(video_summary, e.message)
  rescue OpenaiSummaryService::ApiError, OpenaiSummaryService::NetworkError => e
    mark_failed(video_summary, e.message)
  rescue StandardError => e
    Rails.logger.error("[GenerateVideoSummaryJob] #{e.class}: #{e.message}\n#{e.backtrace&.first(5)&.join("\n")}")
    mark_failed(video_summary, "Something went wrong while generating the summary. Please try again.")
  end

  def mark_failed(video_summary, message)
    return unless video_summary

    video_summary.update!(status: "failed", error_message: message)
    broadcast_update(video_summary)
  end

  def broadcast_update(video_summary)
    Turbo::StreamsChannel.broadcast_replace_to(
      video_summary,
      target: ActionView::RecordIdentifier.dom_id(video_summary),
      partial: "video_summaries/video_summary",
      locals: { video_summary: video_summary }
    )
  rescue StandardError => e
    Rails.logger.warn("[GenerateVideoSummaryJob] Turbo broadcast failed: #{e.message}")
  end
end
