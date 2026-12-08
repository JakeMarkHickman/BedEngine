#pragma once

#include <chrono>

namespace Bed
{
    class Time
    {
    public:
        static float GetDeltaTime() { return m_DeltaTime; };
        void CalculateDeltaTime();

        static float GetFramesPerSecond() { return 1.0 / m_DeltaTime; };
        
    private:
        inline static float m_DeltaTime = 0.0f;
    
        std::chrono::time_point<std::chrono::steady_clock> m_LastTimePoint;
    };    
}