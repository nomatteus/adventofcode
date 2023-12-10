require 'pry'

input = IO.read('./input').strip.split("\n")
# input = IO.read('./input_small').strip.split("\n")

COLORS = [:red, :green, :blue]

# defined in problem
MAX_COLORS = {
  red: 12,
  green: 13,
  blue: 14
}

# input: 1 red, 2 green, 6 blue
# output { red: 1, green: 2, blue: 6 }
def parse_set(set_text)
  picks = set_text.split(", ")
  picks.each_with_object({}) do |pick_text, obj| 
    num, color = pick_text.split
    obj[color.to_sym] = num.to_i
  end
end

# Game 1: 3 blue, 4 red; 1 red, 2 green, 6 blue; 2 green
def parse_game(game_text)
  game_id_text, sets_text = game_text.split(": ")
  sets = sets_text.split("; ").map { |set_text| parse_set(set_text) }

  {
    game_id: game_id_text.scan(/\d+/).first.to_i,
    sets: sets
  }
end

def game_possible?(sets)
  sets.all? do |set|
    MAX_COLORS.all? do |color, max|
      !set.key?(color) || set[color] <= max
    end
  end
end

# part 2: min cubes we need to play this game
def min_cubes(sets)
  COLORS.map do |color|
    sets.max_by { |set| set.fetch(color, 0) }[color]
  end
end

input_parsed = input.map { |text| parse_game(text) }

result1 = input_parsed
  .select { |game| game_possible?(game[:sets]) }
  .sum { |game| game[:game_id] } 

result2 = input_parsed
  .map { |game| min_cubes(game[:sets]).reduce(:*) }
  .sum

part1 = result1
part2 = result2

puts "Part 1: #{part1}" # 2439
puts "Part 2: #{part2}" # 63711
