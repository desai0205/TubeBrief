module VideoSummariesHelper
  def status_badge_classes(status)
    case status
    when "completed"
      "bg-emerald-100 text-emerald-800 ring-emerald-200"
    when "processing", "pending"
      "bg-amber-100 text-amber-800 ring-amber-200"
    when "failed"
      "bg-red-100 text-red-800 ring-red-200"
    else
      "bg-slate-100 text-slate-800 ring-slate-200"
    end
  end

  def status_label(status)
    status.to_s.humanize
  end

  def format_summary_date(time)
    time.strftime("%b %-d, %Y · %-I:%M %p")
  end
end
