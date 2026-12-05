#One example of a realistic implementation bug presented by the group: In testing p_max
#errors, we encountered the following error:
#── Failure: invalid p_max errors ──────────────────────────────────────────────────────
#`spider(...)` threw an error with unexpected message.
#Expected match: "p_max must be an integer"
#Actual message: "p_max must be less than or equal to number of predictors in X."
#Backtrace:
#  ▆
#1. ├─testthat::expect_error(...)
#2. │ └─testthat:::quasi_capture(...)
#3. │   ├─testthat (local) .capture(...)
#4. │   │ └─base::withCallingHandlers(...)
#5. │   └─rlang::eval_bare(quo_get_expr(.quo), quo_get_env(.quo))
#6. └─global spider(...)
#Error:
#  ! Test failed with 1 failure and 0 successes.
#Backtrace:
#  ▆
#1. └─testthat::test_that(...)
#2. └─testthat:::test_code(code, parent.frame())
#3. ├─withr (local) `<fn>`()
#4. └─reporter$end_test(context = reporter$.context, test = test)
#5. └─cli::cli_abort(...)
#6. └─rlang::abort(...)

#meaning the order of the p_max tests were not matched in the expected order. This was exposed by the invalid p_max error test because, with the example input, ncol = 2 and
#p_max = 2.5, the range is tested before the type. In order to correct this behavior, the p_max check "p_max must be less than or equal to number of predictors in X." was made to be the final p_max check rather than the third.
