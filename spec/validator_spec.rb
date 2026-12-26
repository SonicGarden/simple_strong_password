RSpec.describe ActiveModel::Validations::StrongPasswordValidator do
  let(:model_class) do
    _opts = options
    Struct.new(:password) do
      include ActiveModel::Validations
      validates :password, presence: true, strong_password: _opts

      def self.name
        'DummyModel'
      end
    end
  end
  let(:options) { true }

  let(:model) { model_class.new(password) }

  describe 'validate' do
    context 'When it contains three types of lowercase letters, uppercase letters, and numbers' do
      let(:password) { 'aaAA00' }

      it 'Pass validation' do
        expect(model.valid?).to eq true
      end
    end

    context 'When it contains three types of lowercase letters, uppercase letters, and symbols' do
      let(:password) { 'aaAA--' }

      it 'Pass validation' do
        expect(model.valid?).to eq true
      end
    end

    context 'When two types of characters' do
      let(:password) { 'aaaa--' }

      it 'insufficient_password_characters error' do
        model.valid?
        expect(model.errors).to be_of_kind(:password, :insufficient_password_characters)
      end
    end

    context 'When the required_char_category_count option is set' do
      let(:password) { 'aaaa--' }
      let(:options) do
        { required_char_category_count: 2 }
      end

      it 'Pass validation' do
        expect(model.valid?).to eq true
      end
    end

    {
      'a double quote' => 'aaaa00"',
      'a single quote' => "aaaa00'",
      'a backslash' => 'aaaa00\\',
      # Not ASCII, but accepted as symbols for backward compatibility
      'a right double quotation mark (U+201D)' => "aaaa00\u201D",
      'a right single quotation mark (U+2019)' => "aaaa00\u2019",
    }.each do |name, value|
      context "When it contains lowercase letters, numbers, and #{name}" do
        let(:password) { value }

        it 'Pass validation' do
          expect(model.valid?).to eq true
        end
      end
    end

    context 'When it contains only lowercase letters and numbers' do
      let(:password) { 'aaaa00' }

      it 'insufficient_password_characters error' do
        model.valid?
        expect(model.errors).to be_of_kind(:password, :insufficient_password_characters)
      end
    end
  end

  describe 'SYMBOL_REGEXP' do
    it 'matches all printable ASCII characters except letters and numbers' do
      symbols = (0x20..0x7e).map(&:chr).grep_v(/[a-zA-Z0-9]/)

      expect(symbols.size).to eq 33
      expect(symbols.grep_v(described_class::SYMBOL_REGEXP)).to eq []
    end
  end
end
