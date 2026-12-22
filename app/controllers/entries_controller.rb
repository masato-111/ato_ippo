class EntriesController < ApplicationController
  before_action :require_student, only: %i[create attend]

  def create
    opportunity = Opportunity.open_now.find(params[:opportunity_id])
    help_request = Current.user.help_requests.find_by(id: params[:help_request_id])
    entry = Current.user.entries.new(opportunity: opportunity, help_request: help_request)

    if entry.save
      redirect_to mypage_path, notice: "応募しました。"
    else
      redirect_to opportunity, alert: "この機会にはすでに応募しています。"
    end
  end

  def accept
    entry = Entry.applied.where(opportunity: Current.user.opportunities).find(params[:id])
    entry.accepted!
    redirect_to mypage_path, notice: "応募を受け入れました。", status: :see_other
  end

  def attend
    Current.user.entries.accepted.find(params[:id]).attended!
    redirect_to mypage_path, notice: "参加を記録しました。", status: :see_other
  end
end
