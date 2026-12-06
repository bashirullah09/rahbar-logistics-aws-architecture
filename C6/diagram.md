# Task C6 Diagram — Graceful Scale-Out & Scale-In Flow

- [Scale-Out] ---> [Instance Boot + App Health Check] ---> [Ready to Serve Traffic]
- [Scale-In]  ---> [Stop New Requests + Drain In-Flight] ---> [Flush Logs to S3] ---> [Terminate]
