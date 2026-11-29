RSpec.describe ComicInfo::Metron::IssuePage do
  it 'has a slug and a number' do
    saga = described_class.new 'https://metron.cloud/issue/saga-2012-1/'

    expect(saga).to be_valid
    expect(saga.slug).to eq 'saga-2012-1'
    expect(saga.number).to eq '1'
  end

  it 'reads a slug without its slash' do
    expect(described_class.new('https://metron.cloud/issue/saga-1').slug).to eq 'saga-1'
  end

  it 'is not valid for a URL that is not a Metron issue page' do
    urls = [
      'https://metron.cloud/series/saga-2012/',
      'https://metron.cloud/issue/saga-1/edit/',
      'https://metron.cloud/issue/',
      'https://metron.cloud/issue/1/',
      'https://example.org/issue/saga-1/',
      'not a URL',
      nil
    ]

    urls.each do |url|
      page = described_class.new url

      expect(page).not_to be_valid, url.inspect
      expect(page.slug).to be_nil
    end
  end

  it 'searches for the series by its longest words first, numbers last' do
    rio = described_class.new 'https://metron.cloud/issue/doug-wildeys-rio-the-complete-saga-2012-1/'

    expect(rio.search_words).to eq %w[complete wildeys doug saga rio the 2012]
  end

  it 'could be in a series whose name starts its slug' do
    saga = described_class.new 'https://metron.cloud/issue/saga-2012-1/'
    rio  = described_class.new 'https://metron.cloud/issue/doug-wildeys-rio-the-complete-saga-2012-1/'

    expect(saga.could_be?(series: 'Saga')).to be true
    expect(saga.could_be?(series: 'Saga of the Swamp Thing')).to be false
    expect(rio.could_be?(series: "Doug Wildey's Rio: The Complete Saga")).to be true
    expect(rio.could_be?(series: 'Rio')).to be false
  end

  it 'slugs a series name as lowercase ASCII words joined by hyphens' do
    spider_man = described_class.new 'https://metron.cloud/issue/spider-man-deadpool-2016-1/'
    pokemon    = described_class.new 'https://metron.cloud/issue/pokemon-adventures-1/'

    expect(spider_man.could_be?(series: 'Spider-Man / Deadpool')).to be true
    expect(pokemon.could_be?(series: 'Pokémon Adventures')).to be true
  end
end
