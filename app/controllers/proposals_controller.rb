class ProposalsController < ApplicationController
  before_action :require_verified_provider, only: %i[new create]
  before_action :set_help_request, only: %i[new create]

  def new
    @proposal = @help_request.proposals.new
  end

  def create
    @proposal = @help_request.proposals.new(proposal_params)
    @proposal.provider = Current.user
    if @proposal.save
      redirect_to mypage_path, notice: "受け付けました。運営の確認後に本人へ届きます。"
    else
      render :new, status: :unprocessable_content
    end
  end

  def accept
    my_proposals.offered.find(params[:id]).accepted!
    redirect_to mypage_path, notice: "よーい！提案を選びました。参加方法を確認してください。", status: :see_other
  end

  def attend
    my_proposals.accepted.find(params[:id]).attended!
    redirect_to mypage_path, notice: "ドン！参加を記録しました。", status: :see_other
  end

  private
    def set_help_request
      @help_request = HelpRequest.approved.find(params[:help_request_id])
    end

    # 自分のリクエストに届いた、承認済みの提案だけを操作できる
    def my_proposals
      Proposal.approved.where(help_request: Current.user.help_requests)
    end

    def proposal_params
      params.expect(proposal: %i[title description cost online duration_minutes schedule join_info])
    end
end
