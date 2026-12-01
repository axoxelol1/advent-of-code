def parse(file)
  File.readlines(file, chomp: true).map(&:to_i)
end

def part1(ids)
  counts = Array.new(1000, 0)

  ids.each do |id|
    counts[id] += 1
  end

  counts.each_with_index.max(3).map(&:last).reduce(:*)
end

def part2(ids)
  counts = Array.new(1000, 0)

  ids.each do |id|
    counts[id] += 1
  end

  counts.each_with_index.reject { |n| n[0].zero? }.min(3).map(&:last).reduce(:*)
end

ids = parse('input.txt')
puts('Part 1: ', part1(ids))
puts('Part 2: ', part2(ids))
