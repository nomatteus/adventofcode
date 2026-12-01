require 'pry'

input_file = './input'
# input_file = './input_small'

input = IO.read(input_file).strip.split.map(&:to_i)

sorted = input.tally.sort

part1 = sorted.last(3).map(&:first).reduce(:*)
part2 = sorted.first(3).map(&:first).reduce(:*)

puts "Part 1: #{part1}" # 50516100
puts "Part 2: #{part2}" # 65444400
