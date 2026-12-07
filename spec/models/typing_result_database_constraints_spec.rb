require "rails_helper"

RSpec.describe "TypingResult database constraints", type: :model do
  let(:user) { create(:user) }

  def insert_result(overrides = {})
    attributes = {
      user_id: user.id,
      wpm: 50.0,
      cpm: 300.0,
      accuracy: 95.0,
      miss_count: 3,
      elapsed_time: 120,
      article_text: "a" * 50,
      correct_count: 10,
      created_at: Time.current,
      updated_at: Time.current
    }

    TypingResult.insert_all!([ attributes.merge(overrides) ])
  end

  describe "required columns" do
    %i[wpm cpm accuracy miss_count elapsed_time article_text].each do |column|
      it "rejects NULL for #{column}" do
        expect { insert_result(column => nil) }
          .to raise_error(ActiveRecord::StatementInvalid)
      end
    end
  end

  describe "numeric ranges" do
    {
      wpm: [ -0.1, 400.1 ],
      cpm: [ -0.1, 2000.1 ],
      accuracy: [ -0.1, 100.1 ],
      miss_count: [ -1, 100_001 ],
      elapsed_time: [ -1, 86_401 ]
    }.each do |column, invalid_values|
      invalid_values.each do |value|
        it "rejects #{column}=#{value}" do
          expect { insert_result(column => value) }
            .to raise_error(ActiveRecord::StatementInvalid)
        end
      end
    end

    it "accepts each range boundary" do
      {
        wpm: [ 0, 400 ],
        cpm: [ 0, 2000 ],
        accuracy: [ 0, 100 ],
        miss_count: [ 0, 100_000 ],
        elapsed_time: [ 0, 86_400 ]
      }.each do |column, values|
        values.each { |value| insert_result(column => value) }
      end
    end
  end

  describe "article_text length" do
    it "rejects an empty body" do
      expect { insert_result(article_text: "") }
        .to raise_error(ActiveRecord::StatementInvalid)
    end

    it "rejects a body longer than 10,000 characters" do
      expect { insert_result(article_text: "a" * 10_001) }
        .to raise_error(ActiveRecord::StatementInvalid)
    end

    it "accepts bodies at both length boundaries" do
      insert_result(article_text: "a", correct_count: 1)
      insert_result(article_text: "a" * 10_000, correct_count: 10_000)
    end
  end

  describe "correct_count range" do
    it "allows NULL" do
      expect { insert_result(correct_count: nil) }.not_to raise_error
    end

    it "rejects a negative count" do
      expect { insert_result(correct_count: -1) }
        .to raise_error(ActiveRecord::StatementInvalid)
    end

    it "rejects a count greater than the body length" do
      expect { insert_result(correct_count: 51) }
        .to raise_error(ActiveRecord::StatementInvalid)
    end

    it "accepts zero and the body length" do
      insert_result(correct_count: 0)
      insert_result(correct_count: 50)
    end
  end
end
