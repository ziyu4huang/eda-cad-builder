Modify the module `dbi_enc` to incorporate enable pin for enabling and disabling data bus inversion operation. 


### Additional Requirements
- **Inputs:**
  - `dbi_enable`: Input signal indicating when to enable and disable 'data bus inversion' operation.

### Expected Behavior

1. when `dbi_enable` pin is high, the module should operate normally if `dbi_enable` is low then the module passes the input without any operation after a clock cycle and the `dbi_cntrl[4:0]` output signal will be 00000.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/dbi_enc.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `dbi_enc`)— 檔名不拘,toplevel 以參數為準。