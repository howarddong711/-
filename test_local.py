import requests
import os
import sys

def test_website():
    """测试网站的基本功能"""
    base_url = "http://localhost:5000"
    
    print("开始测试电影节排片表生成器网站...")
    
    # 测试首页访问
    try:
        response = requests.get(base_url)
        if response.status_code == 200:
            print("✅ 首页访问成功")
        else:
            print(f"❌ 首页访问失败，状态码: {response.status_code}")
            return False
    except requests.exceptions.ConnectionError:
        print("❌ 无法连接到服务器，请确保应用正在运行")
        return False
    
    # 测试文件上传功能
    try:
        # 创建一个测试图片文件
        test_image_path = "test_image.jpg"
        with open(test_image_path, "wb") as f:
            f.write(b"fake image data")
        
        # 上传文件
        with open(test_image_path, "rb") as f:
            files = {"avatar": f}
            response = requests.post(f"{base_url}/upload", files=files)
        
        # 删除测试文件
        os.remove(test_image_path)
        
        if response.status_code == 200:
            print("✅ 文件上传功能正常")
            image_url = response.json().get("image")
            if image_url:
                print(f"   上传的图片URL: {base_url}{image_url}")
        else:
            print(f"❌ 文件上传失败，状态码: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ 文件上传测试出错: {str(e)}")
        return False
    
    print("\n所有测试通过！网站功能正常。")
    return True

if __name__ == "__main__":
    print("请确保您已经运行了Flask应用 (python app.py)")
    input("按Enter键继续测试...")
    
    success = test_website()
    
    if not success:
        print("\n测试失败，请检查错误信息并修复问题。")
        sys.exit(1) 