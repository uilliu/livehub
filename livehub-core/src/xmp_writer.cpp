#include "livehub/xmp_writer.h"
#include "livehub/file_utils.h"
#include <cstring>
#include <sstream>
#include <vector>

namespace livehub {

std::string buildGCameraXmp(int32_t videoOffset) {
    std::ostringstream oss;
    oss << "<?xpacket begin=\"\xef\xbb\xbf\" id=\"W5M0MpCehiHzreSzNTczkc9d\"?>"
        << "<x:xmpmeta xmlns:x=\"adobe:ns:meta/\">"
        << "<rdf:RDF xmlns:rdf=\"http://www.w3.org/1999/02/22-rdf-syntax-ns#\">"
        << "<rdf:Description rdf:about=\"\""
        << " xmlns:GCamera=\"http://ns.google.com/photos/1.0/camera/\">"
        << "<GCamera:MotionPhoto>1</GCamera:MotionPhoto>"
        << "<GCamera:MotionPhotoVersion>1</GCamera:MotionPhotoVersion>"
        << "<GCamera:MotionPhotoOffset>" << videoOffset << "</GCamera:MotionPhotoOffset>"
        << "</rdf:Description>"
        << "</rdf:RDF>"
        << "</x:xmpmeta>"
        << "<?xpacket end=\"w\"?>";
    return oss.str();
}

ErrorCode insertXmpIntoJpeg(const std::string& jpegPath, const std::string& xmpXml) {
    auto file_data = readFile(jpegPath);
    if (!file_data.has_value()) {
        return file_data.err().code();
    }
    auto& data = file_data.value();

    if (data.size() < 4 || data[0] != 0xFF || data[1] != 0xD8) {
        return ERR_JPEG_PARSE_FAILED;
    }

    std::string xmp_packet = "http://ns.adobe.com/xap/1.0/\x00" + xmpXml;
    uint16_t app1_length = static_cast<uint16_t>(xmp_packet.size() + 2);

    std::vector<uint8_t> app1;
    app1.push_back(0xFF);
    app1.push_back(0xE1);
    app1.push_back(static_cast<uint8_t>((app1_length >> 8) & 0xFF));
    app1.push_back(static_cast<uint8_t>(app1_length & 0xFF));
    app1.insert(app1.end(), xmp_packet.begin(), xmp_packet.end());

    std::vector<uint8_t> output;
    output.insert(output.end(), data.begin(), data.begin() + 2);
    output.insert(output.end(), app1.begin(), app1.end());
    output.insert(output.end(), data.begin() + 2, data.end());

    return writeFile(jpegPath, output);
}

}  // namespace livehub
