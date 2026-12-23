class MypagesController < ApplicationController
  def show
    user = Current.user
    if user.student?
      @help_requests = user.help_requests.includes(:proposals, :entries).order(created_at: :desc)
      @proposals = Proposal.approved.where(help_request: user.help_requests).includes(:provider, :help_request)
      @entries = user.entries.includes(:opportunity)
    else
      @opportunities = user.opportunities.order(created_at: :desc)
      @sent_proposals = user.proposals.includes(:help_request)
      @received_entries = Entry.where(opportunity: user.opportunities).includes(:user, :opportunity)
    end
  end
end
