# frozen_string_literal: true

class Repository < ApplicationRecord
  extend Enumerize

  SUPPORTED_LANGUAGES = %i[ruby javascript].freeze

  belongs_to :user

  has_many :checks,
           class_name: 'Repository::Check',
           dependent: :destroy,
           inverse_of: :repository

  enumerize :language, in: SUPPORTED_LANGUAGES

  def latest_check
    checks.order(created_at: :desc).first
  end
end
