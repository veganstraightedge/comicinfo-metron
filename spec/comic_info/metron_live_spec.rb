# Calls the real Metron API, and is skipped when METRON_TOKEN isn't set.
RSpec.describe ComicInfo::Metron do
  subject(:metron) { described_class.new token: ENV.fetch('METRON_TOKEN', ''), user_agent: 'comicinfo-metron-specs/1.0' }

  before { skip 'METRON_TOKEN is not set' if ENV.fetch('METRON_TOKEN', '').strip.empty? }

  context 'with the live API' do
    it 'finds Saga #1 and fills it in' do
      issue = ComicInfo.load fixture_path('saga_1_2012.xml')

      match = metron.matches(issue).first
      expect(match.id).to eq '7997'
      expect(match.series).to eq 'Saga'
      expect(match.number).to eq '1'

      found = metron.issue match
      expect(found.series).to eq 'Saga'
      expect(found.number).to eq '1'
      expect(found.year).to eq 2012
      expect(found.month).to eq 3
      expect(found.publisher).to eq 'Image Comics'
      expect(found.writer).to include 'Brian K. Vaughan'
    end
  end
end
