(in-package :read-nbt)
;listって引数名悪い
(defun parser-helper (type-num tag-name list)
  (list
          (car (rassoc type-num write-nbt::*tag-type-number-alist*));後で直す
          tag-name
          list))

(defun read-unicode-string (stream nbytes)
       (let ((buf (nibbles:make-octet-vector nbytes)))
            (read-sequence buf stream)
            (babel:octets-to-string buf :encoding :utf-8)))

(defun parse-string (binary-stream)
  (let ((string-length (nibbles:read-sb16/le binary-stream)))
    (read-unicode-string binary-stream string-length)))

(defmacro ten-case (num zero-form one-form two-form three-form four-form five-form six-form seven-form eight-form nine-form ten-form)
          `(case ,num
                 (0 ,zero-form)
                 (1 ,one-form)
                 (2 ,two-form)
                 (3 ,three-form)
                 (4 ,four-form)
                 (5 ,five-form)
                 (6 ,six-form)
                 (7 ,seven-form)
                 (8 ,eight-form)
                 (9 ,nine-form)
                 (10 ,ten-form)))

(defun parse-compound (binary-stream)
       (cons 'list
             (loop for tag-byte-num = (read-byte binary-stream)
                   until (zerop tag-byte-num)
                   collect (parse-tags binary-stream tag-byte-num))))

(defun parse-list (binary-stream)
  (let ((type-num (read-byte binary-stream))
        (amount-of-element (nibbles:read-sb32/le binary-stream)))
       (cons (ten-case type-num
                                                     'end-of-compound
                                                     'byte
                                                     'short
                                                     'integer
                                                     'long
                                                     'float
                                                     'double
                                                     ()
                                                     'string
                                                     'list
                                                     'compound)
                                           (loop repeat amount-of-element
                                                 collect (ten-case type-num  
                                                                   ()
                                                                   (read-byte binary-stream)
                                                                   (nibbles:read-sb16/le binary-stream)
                                                                   (nibbles:read-sb32/le binary-stream)  
                                                                   (nibbles:read-sb64/le binary-stream)
                                                                   (nibbles:read-ieee-single/le binary-stream)
                                                                   (nibbles:read-ieee-double/le binary-stream)
                                                                   ()
                                                                   (parse-string binary-stream)
                                                                   (parse-list binary-stream)
                                                                   (parse-compound binary-stream))))))

(defun parse-tags (binary-stream &optional (type-number (read-byte binary-stream)))
       (ten-case type-number
              ()
              (parser-helper 1
                             (parse-string binary-stream)
                             (read-byte binary-stream))
              (parser-helper 2
                             (parse-string binary-stream)
                             (nibbles:read-sb16/le binary-stream))
              (parser-helper 3
                             (parse-string binary-stream)
                             (nibbles:read-sb32/le binary-stream))
              (parser-helper 4
                             (parse-string binary-stream)
                             (nibbles:read-sb64/le binary-stream))
              (parser-helper 5
                             (parse-string binary-stream)
                             (nibbles:read-ieee-single/le binary-stream))
              (parser-helper 6
                             (parse-string binary-stream)
                             (nibbles:read-ieee-double/le binary-stream))
              ()
              (parser-helper 8
                             (parse-string binary-stream)
                             (parse-string binary-stream))
              (parser-helper 9
                             (parse-string binary-stream)
                             (let ((a (parse-list binary-stream)));ひどい変数名だ!
                               (if (equalp (car a) 'compound)
                                   `(list 'compound ,@(cdr a))
                                   (list 'quote a))))
              (parser-helper 10
                             (parse-string binary-stream)
                             (parse-compound binary-stream))))
;; NOTE: To run this test file, execute `(asdf:test-system :cl-nbt)' in your Lisp.
