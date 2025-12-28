#include <opencv2/opencv.hpp>
#include <iostream>
#include <vector>

int main() {
    std::cout << "OpenCV Version: " << CV_VERSION << std::endl;

    // Create a simple image
    int width = 640;
    int height = 480;
    cv::Mat img(height, width, CV_8UC3, cv::Scalar(0, 0, 0));

    // Draw a red circle
    cv::circle(img, cv::Point(width/2, height/2), 100, cv::Scalar(0, 0, 255), -1);
    
    // Draw some text
    cv::putText(img, "Hello LoongArch!", cv::Point(50, 50), 
                cv::FONT_HERSHEY_SIMPLEX, 1.0, cv::Scalar(255, 255, 255), 2);

    // Save the image
    std::string filename = "test_output.jpg";
    if (cv::imwrite(filename, img)) {
        std::cout << "Success: Image saved to " << filename << std::endl;
    } else {
        std::cerr << "Error: Could not save image." << std::endl;
        return 1;
    }

    return 0;
}
