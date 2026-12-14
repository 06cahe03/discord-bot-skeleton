class QuoteBook
  def initialize
    @quotes = []
    @last_random = nil
  end

  def add(text)
    text = text.strip
    raise ArgumentError, "Ett citat kan inte vara tomt." if text.empty?
    raise ArgumentError, "Det citatet finns redan." if @quotes.include?(text)
    raise ArgumentError, "Ett citat får vara högst 200 tecken." if text.length > 200

    @quotes << text
  end

  def remove(num)
    num = num.to_i
    raise ArgumentError, "Ogiltigt nummer." if num <= 0
    raise ArgumentError, "Det citatet finns inte." if @quotes.length < num
    @quotes.delete_at(num - 1)
  end

  def random
    # one or less will always return the same or nothing
    # the reject wont work with only one entry
    if count <= 1
      @last_random = @quotes.sample
    else
      @last_random = @quotes.reject {|x| x == @last_random}.sample
    end
    return @last_random
  end

  def count
    @quotes.length
  end

  def list
    @quotes.each_with_index.map {|x, i| "#{i + 1}. #{x}"}.join("\n")
  end
end
