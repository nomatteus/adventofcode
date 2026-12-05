require 'pry'

input = IO.read('./input').strip.split('')
# input = IO.read('./input_small').strip.split('')

@waypoints = "roygbv".split('')
@waypoints_to_index = @waypoints.map.with_index { |w, i| [w, i] }.to_h

def distance(curpos, nextpos)
  dist = @waypoints_to_index[nextpos] - @waypoints_to_index[curpos]
  # Must always move forward
  dist = dist + 6 if dist <= 0
  dist
end

def color_at_distance(current_color, distance)
  i = (@waypoints_to_index[current_color] + distance) % @waypoints.size
  @waypoints[i]
end


# Part 1
current_waypoint = 'r'
total_distance = 0
input.each do |next_waypoint|
  # puts "from #{current_waypoint} to #{next_waypoint} is distance #{distance(current_waypoint, next_waypoint)}"
  total_distance += distance(current_waypoint, next_waypoint)
  # puts "distance is now #{total_distance}"
  current_waypoint = next_waypoint
end
part1 = total_distance

# Part 2
current_waypoint = 'r'

remaining_colors = input.tally
remaining_colors.default = 0

new_program = []
total_distance2 = 0
input.size.times do
  # Find maximum distance
  6.downto(1).each do |potential_distance|
    potential_color = color_at_distance(current_waypoint, potential_distance)
    if remaining_colors[potential_color] > 0
      new_program << potential_color
      current_waypoint = potential_color
      total_distance2 += potential_distance
      remaining_colors[potential_color] -= 1
      break
    end
  end
end

puts "New program for part 2 is: #{new_program.join}"

part2 = total_distance2

puts "Part 1: #{part1}" # 3559
puts "Part 2: #{part2}" # 5833
