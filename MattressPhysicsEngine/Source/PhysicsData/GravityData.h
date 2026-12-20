#pragma once

namespace Mattress 
{
    enum GravityShape
    {
        Infinite,
        AABB,
        Sphere
    };

    enum GravityMode
    {
        Directional, //Points in a direction I.E. 0.0, 1.0, 0.0 would be up
        Point //Points to a location in world space I.E. 0.0, 0.0, 0.0 would be world centre
    };

    enum GravityBlend
    {
        Override,
        Additive
    };

    struct GravityFieldData
    {
        GravityShape Shape;
        GravityMode Mode;
        GravityBlend Blend;
    };
}