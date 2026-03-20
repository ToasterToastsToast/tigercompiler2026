#ifndef TIGER_LEX_SCANNER_H_
#define TIGER_LEX_SCANNER_H_

#include <algorithm>
#include <cstdarg>
#include <iostream>
#include <string>

#include "scannerbase.h"
#include "tiger/errormsg/errormsg.h"
#include "tiger/parse/parserbase.h"

class Scanner : public ScannerBase {
public:
  Scanner() = delete;
  explicit Scanner(std::string_view fname, std::ostream &out = std::cout)
      : ScannerBase(std::cin, out), comment_level_(1), char_pos_(1),
        errormsg_(std::make_unique<err::ErrorMsg>(fname)) {
    switchStreams(errormsg_->infile_, out);
  }

  /**
   * Output an error
   * @param message error message
   */
  void Error(int pos, std::string message, ...) {
    va_list ap;
    va_start(ap, message);
    errormsg_->Error(pos, message, ap);
    va_end(ap);
  }

  /**
   * Getter for `tok_pos_`
   */
  [[nodiscard]] int GetTokPos() const { return errormsg_->GetTokPos(); }

  /**
   * Transfer the ownership of `errormsg_` to the outer scope
   * @return unique pointer to errormsg
   */
  [[nodiscard]] std::unique_ptr<err::ErrorMsg> TransferErrormsg() {
    return std::move(errormsg_);
  }

  int lex();

private:
  int comment_level_;
  std::string string_buf_;
  int char_pos_;
  std::unique_ptr<err::ErrorMsg> errormsg_;

  /**
   * NOTE: do not change all the funtion signature below, which is used by
   * flexc++ internally
   */
  int lex_();
  int executeAction_(size_t ruleNr);

  void print();
  void preCode();
  void postCode(PostEnum_ type);
  void adjust();
  void adjustStr();
};

inline int Scanner::lex() { return lex_(); }

inline void Scanner::preCode() {
  // Optionally replace by your own code
}

inline void Scanner::postCode(PostEnum_ type) {
  // Optionally replace by your own code
}

inline void Scanner::print() { print_(); }

inline void Scanner::adjust() {
  errormsg_->tok_pos_ = char_pos_;
  char_pos_ += length();
}

// inline void Scanner::adjustStr() { char_pos_ += length(); }
inline void Scanner::adjustStr() {
  char_pos_ += length();
  // 1. 获取当前匹配的原始字符串（比如 "hello\n"）
  std::string raw = matched();
  string_buf_.clear(); // 清空缓冲区

  // 2. 遍历字符串（跳过首尾的双引号）
  for (size_t i = 1; i < raw.size() - 1; ++i) {
    if (raw[i] == '\\') {
      // 3. 处理转义字符
      ++i; // 跳过反斜杠，看下一个字符
      switch (raw[i]) {
      case 'n':
        string_buf_ += '\n';
        break; // 换行
      case 't':
        string_buf_ += '\t';
        break; // 制表符
      case '"':
        string_buf_ += '"';
        break; // 双引号
      case '\\':
        string_buf_ += '\\';
        break; // 反斜杠
      default:
        string_buf_ += raw[i];
        break; // 其他转义字符按原样保留
      }
    } else {
      // 4. 普通字符直接加入缓冲区
      string_buf_ += raw[i];
    }
  }

  // 5. 关键！设置处理后的字符串（实验强制要求）
  setMatched(string_buf_);
}
#endif // TIGER_LEX_SCANNER_H_
