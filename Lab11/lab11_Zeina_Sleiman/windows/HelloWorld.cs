using System;

namespace HelloWorldZeinaSleiman
{
    class Program
    {
        static void Main(string[] args)
        {
            Console.WriteLine("Hello, World from Zeina_Sleiman!");

            // The Start Menu shortcut passes --pause so the console window
            // stays open long enough to read the message.
            if (args.Length > 0 && args[0] == "--pause")
            {
                Console.WriteLine();
                Console.Write("Press Enter to exit...");
                Console.ReadLine();
            }
        }
    }
}
