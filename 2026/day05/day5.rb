require 'pry'

input_file = './input'
# input_file = './input_small'
input = IO.read(input_file).strip.split

ops_matchers = {
  append: /\[(\d+)\]/,
  mult: /\[\*(\d+)\]/,
  div: /\[\/(\d+)\]/,
  replace: /\[(\d+)\->(\d+)\]/,
  oct: /\[oct\]/,
  bksp: /\[bksp\]/,
}

class OpsParser
  APPEND  = /\[(\d+)\]/
  MULT    = /\[\*(\d+)\]/
  DIV     = /\[\/(\d+)\]/
  REPLACE = /\[(\d+)\->(\d+)\]/
  OCT     = /\[oct\]/
  BKSP    = /\[bksp\]/

  def self.parse(string)
    if (match = APPEND.match(string))
      { op: :append, values: [match[1].to_i] }
    elsif (match = MULT.match(string))
      { op: :mult, values: [match[1].to_i] }
    elsif (match = DIV.match(string))
      { op: :div, values: [match[1].to_i] }
    elsif (match = REPLACE.match(string))
      { op: :replace, values: [match[1].to_i, match[2].to_i] }
    elsif (match = OCT.match(string))
      { op: :oct, values: [] }
    elsif (match = BKSP.match(string))
      { op: :bksp, values: [] }
    else
      raise "Error: Cannot parse string: #{string}"
    end 
  end
end

class FancyMicrowave
  attr_accessor :value

  def initialize
    # Initial value
    @value = 0
  end

  # Op: [A]
  def append(num)
    @value = "#{@value}#{num}".to_i
  end

  # Op: [*A]
  def mult(num)
    @value *= num
  end

  # Op: [/A]
  def div(num)
    @value /= num
  end

  # Op: [A->B]
  def replace(num_a, num_b)
    @value = @value.to_s.gsub(num_a.to_s, num_b.to_s).to_i
  end

  # Op: [oct]
  def oct
    @value = @value.to_s(8).to_i
  end

  # Op: [bksp]
  def bksp
    @value = @value.to_s.chop.to_i
  end
end

ops = input.map { |op| OpsParser.parse(op) }
button_press_options = ops.repeated_permutation(1) + ops.repeated_permutation(2) + ops.repeated_permutation(3)

# Possible values, map of value to button pushes.
# Initialize with 0 value (no button pushes)
possible_values = { 0 => [] }

button_press_options.each do |ops|
  m = FancyMicrowave.new
  ops.each { |op| m.send(op[:op], *op[:values]) }
  value = m.value
  possible_values[value] ||= []
  possible_values[value] << ops
end

part1 = possible_values.keys.sum 
part2 = 

puts "Part 1: #{part1}" # 24948
puts "Part 2: #{part2}"
