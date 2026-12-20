The `sorting_engine` module is designed to arrange the elements of the input array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1. It uses the Merge sort algorithm to sort the input array.

Merge Sort is a classic **divide-and-conquer** algorithm that works by **splitting** the array into two halves until each half has only one element (which is already sorted by definition), then **merging** these sorted subarrays back together by repeatedly comparing and picking the smaller of the two “front” elements ("front" element refers to the next unmerged element in that sorted array). This process of splitting and merging continues recursively until the entire array is sorted, resulting in stable behavior (equal elements retain their relative order).


Perform an **area optimization** and **latency optimization** by focusing on modifying the sequential logic and combinational logic. Ensure that:

- The optimized design retains **functional equivalence**.
- The interface module should remain the same.
- The modifications lead to a measurable **reduction in area**, specifically in **wires** and **cells**.
- The minimum reduction threshold must be **11%** to be considered an improvement for wires and **11%** for cells.  
- The latency should be reduced by exactly 1 clock cycle.

## 起點檔(repo 內 `src/`;完成品放 `solution/`,檔名自取)
- `src/sorting_engine.sv`

## 交付
- RTL 檔放 `solution/*.sv`(module 名 `sorting_engine`)— 檔名不拘,toplevel 以參數為準。