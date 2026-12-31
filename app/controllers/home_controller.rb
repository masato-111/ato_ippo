class HomeController < ApplicationController
  allow_unauthenticated_access

  def index
    return host_home if Current.user&.provider?

    @opportunities = Opportunity.search.includes(:provider).limit(3)
  end

  private
    def host_home
      @help_requests = HelpRequest.approved.includes(:user, :proposals).order(created_at: :desc).limit(5)
      render :host
    end
end
