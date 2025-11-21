require "open-uri"
require "json"

class GamesController < ApplicationController
  def new
    @letters = Array.new(10) { ("A".."Z").to_a.sample }
    @total_score = session[:total_score].to_i
  end

  def score
    @letters = params[:letters].to_s.split
    @word = params[:word].to_s.strip.upcase
    result = evaluate_word(@word, @letters)
    @message = result[:message]
    @score = result[:score]
    @total_score = update_total_score(@score)
  end

  private

  def evaluate_word(word, letters)
    return { score: 0, message: "Please type a word to play." } if word.blank?
    return { score: 0, message: "Sorry, #{word} cannot be built from the grid." } unless in_grid?(word, letters)
    return { score: 0, message: "Sorry, #{word} does not seem to be an English word." } unless english_word?(word)

    score = word.length
    { score: score, message: "Congratulations! #{word} is a valid English word." }
  end

  def in_grid?(word, letters)
    available = letters.tally
    word.chars.all? do |char|
      available[char] = available.fetch(char, 0) - 1
      available[char] >= 0
    end
  end

  def english_word?(word)
    url = "https://dictionary.lewagon.com/#{word.downcase}"
    serialized = URI.open(url).read
    result = JSON.parse(serialized)
    result["found"]
  rescue StandardError
    false
  end

  def update_total_score(score)
    session[:total_score] = session[:total_score].to_i + score
  end
end
