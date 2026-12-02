# A recorder that keeps what it's handed, for the specs to read
class RecordedResponses
  Recorded = Data.define :url, :body

  attr_reader :all

  def initialize
    @all = []
  end

  def record url:, body:
    all << Recorded.new(url:, body:)
  end

  def urls = all.map(&:url)
end
