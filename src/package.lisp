(uiop:define-package write-nbt
  (:use #:cl
        #:nibbles
        #:babel)
  (:export :tag-byte
           :tag-short
           :tag-integer
           :tag-long
           :tag-float
           :tag-double
           :tag-string
           :tag-list
           :tag-compound
           :nbt-write-byte
           :nbt-write-short
           :nbt-write-integer
           :nbt-write-long
           :nbt-write-float
           :nbt-write-double
           :nbt-write-string
           :nbt-write-list
           :nbt-write-compound
           :*nbt-output*
           :serialize-tags
   :serialize-tags))

(uiop:define-package read-nbt
  (:use #:cl
        #:nibbles
        #:babel)
  (:export :parse-tags
           :end-of-compound
           :compound))

(uiop:define-package cl-nbt
    (:use-reexport #:write-nbt
                   #:read-nbt))
