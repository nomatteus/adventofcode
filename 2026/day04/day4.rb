require 'pry'

lines = IO.read('./input').strip.split
# lines = IO.read('./input_small').strip.split

UNKNOWN_CHARACTER = '?'
def check_lines(lines)
  num_instructions = 0
  lines.each do |line|
    puts "Checking line: #{line}"
    1.upto(line.size) do |candidate_num_instructions|
      print "    Trying #{candidate_num_instructions}..."

      # Track characters we see at position, if any (0-based)
      chars_at_position = {}

      # Current group (e.g. if candidate num instructions is 3, then we're looking at groups of 3)
      cur_group = 0
      # Current character in group, resets for each new group
      cur_char_in_group = 0
      # Iterator for characters in line
      i = 0

      while i < line.size do 
        # If current character is not a question mark, then track it 
        if line[i] != UNKNOWN_CHARACTER
          chars_at_position[cur_char_in_group] ||= []
          chars_at_position[cur_char_in_group] << line[i]
        end

        # Update iterators
        cur_char_in_group += 1
        if cur_char_in_group == candidate_num_instructions
          cur_group += 1
          cur_char_in_group = 0
        end
        i += 1
      end

      # If we only have one character max at each position, then we can create a pattern with this number of instructions
      if chars_at_position.values.map(&:uniq).all? { |v| v.size <= 1 }
        puts " Success! Can make pattern with #{candidate_num_instructions} instructions."
        num_instructions += candidate_num_instructions
        break
      else
        puts " No"
      end
    end
  end
  num_instructions
end

lines_part1 = lines
lines_part2 = [lines.join]

part1 = check_lines(lines_part1)
part2 = check_lines(lines_part2)

puts "Part 1: #{part1}" # 7936
puts "Part 2: #{part2}" # 1532
