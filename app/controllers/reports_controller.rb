class ReportsController < ApplicationController
  before_action :set_reportable

  def new
    @report = Report.new
  end

  def create
    @report = Current.user.reports.new(reportable: @reportable, reason: params.dig(:report, :reason))
    if @report.save
      redirect_to root_path, notice: "通報を受け付けました。運営が確認します。"
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def set_reportable
      @reportable = Report::TYPES.fetch(params[:type]) { raise ActiveRecord::RecordNotFound }.approved.find(params[:id])
    end
end
