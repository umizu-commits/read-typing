class AddConstraintsToTypingResults < ActiveRecord::Migration[8.1]
  def up
    change_column_null :typing_results, :wpm, false
    change_column_null :typing_results, :cpm, false
    change_column_null :typing_results, :accuracy, false
    change_column_null :typing_results, :miss_count, false
    change_column_null :typing_results, :elapsed_time, false
    change_column_null :typing_results, :article_text, false

    add_check_constraint :typing_results,
      "wpm >= 0 AND wpm <= 400",
      name: "chk_typing_results_wpm_range"
    add_check_constraint :typing_results,
      "cpm >= 0 AND cpm <= 2000",
      name: "chk_typing_results_cpm_range"
    add_check_constraint :typing_results,
      "accuracy >= 0 AND accuracy <= 100",
      name: "chk_typing_results_accuracy_range"
    add_check_constraint :typing_results,
      "miss_count >= 0 AND miss_count <= 100000",
      name: "chk_typing_results_miss_count_range"
    add_check_constraint :typing_results,
      "elapsed_time >= 0 AND elapsed_time <= 86400",
      name: "chk_typing_results_elapsed_time_range"
    add_check_constraint :typing_results,
      "char_length(article_text) BETWEEN 1 AND 10000",
      name: "chk_typing_results_article_text_length"
    add_check_constraint :typing_results,
      "correct_count IS NULL OR correct_count BETWEEN 0 AND char_length(article_text)",
      name: "chk_typing_results_correct_count_range"
  end

  def down
    remove_check_constraint :typing_results, name: "chk_typing_results_correct_count_range"
    remove_check_constraint :typing_results, name: "chk_typing_results_article_text_length"
    remove_check_constraint :typing_results, name: "chk_typing_results_elapsed_time_range"
    remove_check_constraint :typing_results, name: "chk_typing_results_miss_count_range"
    remove_check_constraint :typing_results, name: "chk_typing_results_accuracy_range"
    remove_check_constraint :typing_results, name: "chk_typing_results_cpm_range"
    remove_check_constraint :typing_results, name: "chk_typing_results_wpm_range"

    change_column_null :typing_results, :article_text, true
    change_column_null :typing_results, :elapsed_time, true
    change_column_null :typing_results, :miss_count, true
    change_column_null :typing_results, :accuracy, true
    change_column_null :typing_results, :cpm, true
    change_column_null :typing_results, :wpm, true
  end
end
