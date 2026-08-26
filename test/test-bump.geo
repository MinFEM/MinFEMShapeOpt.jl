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
Point(5) = {-2, -3, 0, lc1};
Point(6) = { 0, -2, 0, lc1};
Point(7) = { 2, -3, 0, lc1};
Point(8) = {-1, -3, 0, lc1};
Point(9) = {-1, -2, 0, lc1};
Point(10) = { 1, -2, 0, lc1};
Point(11) = { 1, -3, 0, lc1};


Line(1) = {1, 5};
Bezier(2) = {5, 8, 9, 6};
Bezier(3) = {6, 10, 11, 7};
Line(4) = {7, 2};
Line(5) = {2, 3};
Line(6) = {3, 4};
Line(7) = {4, 1};
Physical Curve("bottom left", 1001) = {1};
Physical Curve("obstacle", 1002) = {2,3};
Physical Curve("bottom right", 1003) = {4};
Physical Curve("right", 1004) = {5};
Physical Curve("top", 1005) = {6};
Physical Curve("left", 1006) = {7};

// Domain
Curve Loop(1) = {1, 2, 3, 4, 5, 6, 7};
Plane Surface(1) = {1};
Physical Surface("domain", 10001) = {1};

Mesh.Algorithm = 6;
Mesh 2;
//Save "cylinder.msh1";
