# frozen_string_literal: true

require 'rubycritic/core/types'
require 'rubycritic/core/rating'

module RubyCritic
  class AnalysedModule
    # Complexity is reduced by a factor of 25 when calculating cost
    COMPLEXITY_FACTOR = 25.0

    attr_accessor :coverage, :name, :pathname, :smells, :churn, :committed_at,
                  :complexity, :duplication, :methods_count
    attr_writer :smells_count, :file_location, :file_name, :line_count

    def initialize(attributes = {})
      @coverage = Types::Params::Float[attributes[:coverage] || 0.0]
      @name = attributes[:name]
      @smells_count = attributes[:smells_count]
      @file_location = attributes[:file_location]
      @file_name = attributes[:file_name]
      @line_count = attributes[:line_count]
      @pathname = attributes[:pathname]
      @smells = Types::Array[attributes[:smells] || []]
      @churn = attributes[:churn]
      @committed_at = attributes[:committed_at]
      @complexity = Types::Params::Float[attributes[:complexity] || Float::INFINITY]
      @duplication = Types::Params::Integer[attributes[:duplication] || 0]
      @methods_count = attributes[:methods_count]
    end

    def path
      @path ||= pathname.to_s
    end

    def file_location
      pathname.dirname
    end

    def file_name
      pathname.basename
    end

    def line_count
      File.read(path).each_line.count
    end

    def cost
      @cost ||= smells.sum(0.0, &:cost) +
                (complexity / COMPLEXITY_FACTOR)
    end

    def coverage_rating
      @coverage_rating ||= Rating.from_cost(100 - coverage)
    end

    def rating
      @rating ||= Rating.from_cost(cost)
    end

    def complexity_per_method
      if methods_count.zero?
        'N/A'
      else
        complexity.fdiv(methods_count).round(1)
      end
    end

    def smells_count
      smells.count
    end

    def smells?
      !smells.empty?
    end

    def smells_at_location(location)
      smells.select { |smell| smell.at_location?(location) }
    end

    def <=>(other)
      [rating.to_s, name] <=> [other.rating.to_s, other.name]
    end

    def to_h
      {
        name: name, path: path, smells: smells,
        churn: churn, committed_at: committed_at, complexity: complexity,
        duplication: duplication, methods_count: methods_count, cost: cost,
        rating: rating
      }
    end

    def to_json(*options)
      to_h.to_json(*options)
    end
  end
end
