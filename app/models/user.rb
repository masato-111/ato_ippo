class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :help_requests, dependent: :destroy
  has_many :entries, dependent: :destroy
  has_many :opportunities, foreign_key: :provider_id, inverse_of: :provider, dependent: :destroy
  has_many :proposals, foreign_key: :provider_id, inverse_of: :provider, dependent: :destroy
  has_many :reports, foreign_key: :reporter_id, inverse_of: :reporter, dependent: :destroy

  enum :role, { student: 0, provider: 1, admin: 2 }

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :nickname, presence: true, length: { maximum: 20 }
  validates :password, length: { minimum: 8 }, allow_nil: true
  validates :organization_name, presence: true, if: :provider?

  # 管理者が確認した提供者だけが投稿できる
  def verified_provider?
    provider? && verified_at.present?
  end
end
