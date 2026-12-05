require 'pry'

input_file = './input'
# input_file = './input_small'
tree_grid = IO.read(input_file).strip.split.map { |row| row.split('') }

TREE = '#'
GROUND = '.'

=begin
General thoughts/approach:
Brute force approach here...

For each tree (`#`) in the grid, we will treat it as the top left point
of a square, then check if there are 3 other points to make it a square:
- Top right point candidates: Every tree in the same line after this one could
be a potential square, so we'll check each one
  - Then for each of those, we will have the distance of the side, so can use that to easily check the other candidates
  - e.g. in first example, we have 0th as the first top left candidate, so check everything in that line:
    - There's only one other tree in 4th position. So distance is 4 (and length is 5)
    - So now we need to check the 4th row, index 0 and 4, and if they both have trees then this is a square.
- Repeat this algorithm for every tree.  

Also this is a symmetrical layout so don't need to worry about which direction we parse in, just be consistent

=end

# Check each tree to see if it is part of a square (treat each tree as the top left, then search for any possible squares)
num_squares = 0
tree_grid.each.with_index do |row, i|
  row.each.with_index do |char, j|
    next unless char == TREE
    puts "found tree at (#{i}, #{j}), assume TOP LEFT and checking for square"
    # binding.pry
    # Found a tree, so i, j is potential top left
    # Now search rest of row to check for top right contenders
    (j+1).upto(row.size - 1).each do |top_right_j|
      puts "#{top_right_j}"
      next unless row[top_right_j] == TREE

      # Now we know the distance from one tree to the other (and the size of the sides is distance + 1)
      distance = top_right_j - j
      puts "found tree at (#{i}, #{top_right_j}), assume TOP RIGHT and checking for square (distance: #{distance}, length of sides: #{distance + 1})"
      
      bottom_row_i = i + distance
      # Ensure bottom row exists
      next unless bottom_row_i <= tree_grid.size - 1

      print "Checking bottom left (#{bottom_row_i}, #{j})... "
      bottom_left = tree_grid[bottom_row_i][j]
      puts bottom_left == TREE ? 'TREE' : 'Not a tree'
      next unless bottom_left == TREE

      print "Checking bottom right (#{bottom_row_i}, #{top_right_j})... "
      bottom_right = tree_grid[bottom_row_i][top_right_j]

      if bottom_right == TREE
        # So now we have a square! 
        num_squares += 1
        puts 'TREE, so we have a SQUARE!'
      else
        puts 'Not a tree'
      end
    end

    puts "---"
  end
end


# binding.pry

part1 = num_squares
part2 = 

puts "Part 1: #{part1}" # 408
puts "Part 2: #{part2}"
