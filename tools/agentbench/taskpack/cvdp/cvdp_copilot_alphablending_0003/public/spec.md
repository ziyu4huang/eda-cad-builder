The module `alphablending` performs alphablending on an image by processing it pixel by pixel using pipelining and packed arrays for image storage. Alpha blending is an image processing technique that combines two images into a single output, where the alpha value for each pixel in the foreground determines its visibility over the background. The implementation includes a finite state machine (FSM) to manage the blending operation, with states for initialization, loading, computing, and storing the blended results. Inputs to the module include the foreground and background images to be blended and the alpha value used for computation. 

Perform a LINT code review on the `alphablending` module, addressing the following issues:

- Overlapping case conditions
- Signal driven by multiple sources.
- Signals flopped as both synchronous and asynchronous
- Blocking assignment in sequential logic process

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/alphablending.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `alphablending`)— 檔名不拘,toplevel 以參數為準。
- 本題另有官方 lint 判準(`verilator --lint-only -Wall`):交付檔名須與其內的 module 名一致(DECLFILENAME — 上一則「檔名不拘」的例外),且不得有 lint 警告。