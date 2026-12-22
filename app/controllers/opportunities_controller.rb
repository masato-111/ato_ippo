class OpportunitiesController < ApplicationController
  allow_unauthenticated_access only: %i[index show]
  before_action :require_verified_provider, only: %i[new create]

  def index
    @barriers = Barrier.clean(params[:barriers])
    @opportunities = Opportunity.search(
      category: params[:category], barriers: @barriers, max_minutes: params[:max_minutes]
    ).includes(:provider)
  end

  def show
    @opportunity = Opportunity.approved.find(params[:id])
    @entry = Current.user&.entries&.find_by(opportunity: @opportunity)
  end

  def new
    @opportunity = Opportunity.new(online: true, beginner_ok: true)
  end

  def create
    @opportunity = Current.user.opportunities.new(opportunity_params)
    if @opportunity.save
      redirect_to mypage_path, notice: "受け付けました。運営の確認後に公開されます。"
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def opportunity_params
      params.expect(opportunity: %i[title description category requirements cost online location
                                    transport_support beginner_ok duration_minutes starts_at join_info])
    end
end
