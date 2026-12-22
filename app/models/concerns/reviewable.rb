# 管理者が承認するまで公開しない投稿の共通処理
module Reviewable
  extend ActiveSupport::Concern

  included do
    enum :review_status, { in_review: 0, approved: 1, rejected: 2 }
    has_many :reports, as: :reportable, dependent: :destroy
  end
end
