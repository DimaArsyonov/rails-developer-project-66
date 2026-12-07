# frozen_string_literal: true

class Repository::Check < ApplicationRecord
  include AASM

  belongs_to :repository

  validates :commit_id, presence: true

  aasm do
    state :created, initial: true
    state :cloning
    state :checking
    state :finished
    state :failed

    event :start_cloning do
      transitions from: :created, to: :cloning
    end

    event :start_checking do
      transitions from: :cloning, to: :checking
    end

    event :finish do
      transitions from: :checking, to: :finished
    end

    event :fail do
      transitions from: %i[created cloning checking], to: :failed
    end
  end

  def report
    return {} if output.blank?

    JSON.parse(output)
  end

  def offense_count
    report.dig('summary', 'offense_count') || 0
  end

  def files_with_offenses
    report.fetch('files', []).select do |file|
      file['offenses'].any?
    end
  end
end
