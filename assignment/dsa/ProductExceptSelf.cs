
// 5.1 — Solution with a prefix[] and a suffix[] 

public class Solution {
    public int[] ProductExceptSelf(int[] nums) {
         int n = nums.Length;
         int [] answer = new int [n];
         int [] suffix = new int[n];
         suffix[0] = 1;
         for(int i =1 ; i < n ; i++ )
         {
            suffix[i] = suffix[i-1] * nums[i-1]; 
         }
         int[] prefix = new int [n];
         prefix[n-1] = 1;
         for(int i = n-2 ; i>= 0 ;i-- )
         {
            prefix[i] = prefix[i+1] * nums[i+1];
         }
              
              for(int i =0 ; i< n ; i++)
         {
            answer[i] = suffix[i] * prefix[i] ; 
         }

        
        return answer;
    }
}

// 5.2 - O(1) Extra Space

public class Solution
{
    public int[] ProductExceptSelf(int[] nums)
    {
        int n = nums.Length;
        int[] answer = new int[n];

        answer[0] = 1;

        for (int i = 1; i < n; i++)
        {
            answer[i] = answer[i - 1] * nums[i - 1];
        }

        int suffix = 1;

        for (int i = n - 1; i >= 0; i--)
        {
            answer[i] *= suffix;
            suffix *= nums[i];
        }

        return answer;
    }
}