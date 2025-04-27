class Order < ApplicationRecord
  belongs_to :restaurant
  has_many :order_items, dependent: :destroy
  accepts_nested_attributes_for :order_items
  validates :status, presence: true, inclusion: { in: ['pending', 'completed'] }

  scope :filter_by, -> (filters) {
    conditions = []

    if filters[:range].present?
      case filters[:range]
      when 'today'
        conditions << arel_table[:created_at].between(Time.zone.now.beginning_of_day..Time.zone.now.end_of_day)
      when 'this_week'
        conditions << arel_table[:created_at].between(Time.zone.now.beginning_of_week..Time.zone.now.end_of_week)
      when 'this_month'
        conditions << arel_table[:created_at].between(Time.zone.now.beginning_of_month..Time.zone.now.end_of_month)
      end
    end

    if filters[:status] == 'pending'
      conditions << arel_table[:status].not_eq('completed')
    elsif filters[:status] == 'completed'
      conditions << arel_table[:status].eq('completed')
    end

    if conditions.any?
      where(conditions.reduce(:and))
    else
      all
    end
  }
end