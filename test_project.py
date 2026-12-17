"""Publish checks without a Roblox account, secrets or network."""
import io
import os
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch, Mock
import project


class PublisherTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        for context in (patch.object(project, "ROOT", Path(tmp.name)), patch.dict(os.environ, {}, clear=True)):
            context.start()
            self.addCleanup(context.stop)
        self.file = Path(tmp.name) / ".env"
        self.file.write_text("ROBLOX_UNIVERSE_ID=12\nROBLOX_PLACE_ID=34\nROBLOX_API_KEY=test=value==\n")
        self.api = Mock()

    def test_config(self):
        self.assertEqual(project.config(), ("12", "34", "test=value=="))
        os.environ["ROBLOX_PLACE_ID"] = "56"
        self.assertEqual(project.config()[1], "56")
        os.environ["ROBLOX_PLACE_ID"] = "not-a-number"
        with self.assertRaises(ValueError):
            project.config()

    def test_missing(self):
        self.file.write_text("")
        with self.assertRaises(ValueError):
            project.config()

    def test_wrong_place(self):
        self.api.open.return_value = io.BytesIO(b'{"universeId":99}')
        with self.assertRaises(ValueError):
            project.publish(b"test", project.config(), self.api)
        self.assertEqual(self.api.open.call_count, 1)
        self.assertEqual(self.api.open.call_args.args[0],
                         "https://apis.roblox.com/universes/v1/places/34/universe")

    def test_publish(self):
        self.api.open.side_effect = (io.BytesIO(b'{"universeId":12}'), io.BytesIO(b'{"versionNumber":77}'))
        with patch("sys.stdout", new_callable=io.StringIO) as stdout:
            self.assertEqual(project.publish(b"fake-place", project.config(), self.api), 77)
            self.assertNotIn("test=value", stdout.getvalue())
        upload = self.api.open.call_args.args[0]
        self.assertEqual(upload.full_url,
                         "https://apis.roblox.com/universes/v1/12/places/34/versions?versionType=Published")
        self.assertEqual(upload.get_method(), "POST")
        self.assertEqual(upload.get_header("X-api-key"), "test=value==")
        self.assertEqual(upload.data, b"fake-place")

    def test_unconfirmed(self):
        self.api.open.side_effect = (io.BytesIO(b'{"universeId":12}'), io.BytesIO(b'{}'))
        with self.assertRaises(ValueError), patch("sys.stdout", new_callable=io.StringIO):
            project.publish(b"test", project.config(), self.api)
        self.assertEqual(self.api.open.call_count, 2)


if __name__ == "__main__":
    unittest.main()
