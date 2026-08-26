//+
SetFactory("OpenCASCADE");

// Change to adjust refinement
lc0 = 0.8;
lc1 = lc0/10;

// Box
Point(1) = {-7, -3, 0, lc0};
Point(2) = { 7, -3, 0, lc0};
Point(3) = { 7, 3, 0, lc0};
Point(4) = {-7, 3, 0, lc0};
Point(5) = {-2, -3, 0, lc0};
Point(6) = { 0, -1, 0, lc1};
Point(7) = { 2, -3, 0, lc0};
Point(8) = { -0.1, -1.1, 0, lc1};
Point(9) = { 0.1, -1.1, 0, lc1};

Line(1) = {1, 5};
Line(2) = {5, 8};
Bezier(3) = {8, 6, 9};
Line(4) = {9, 7};
Line(5) = {7, 2};
Line(6) = {2, 3};
Line(7) = {3, 4};
Line(8) = {4, 1};
Physical Curve("bottom left", 1001) = {1};
Physical Curve("obstacle", 1002) = {2, 3, 4};
Physical Curve("bottom right", 1003) = {5};
Physical Curve("right", 1004) = {6};
Physical Curve("top", 1005) = {7};
Physical Curve("left", 1006) = {8};

// Domain
Curve Loop(1) = {1, 2, 3, 4, 5, 6, 7, 8};
Plane Surface(1) = {1};
Physical Surface("domain", 10001) = {1};

Mesh.Algorithm = 6;
Mesh 2;
//Save "cylinder.msh1";
